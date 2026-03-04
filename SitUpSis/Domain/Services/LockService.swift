//
//  LockService.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-09-24.
//

import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings
import RxCocoa
import RxSwift

protocol LockServiceInput: AnyObject {
    func update(selectedApps: FamilyActivitySelection, timeLimit: TimeInterval)
}

protocol LockServiceOutput: AnyObject {
    var errorOccured: PublishRelay<ErrorPresentable> { get }
    var dayDataSaved: PublishRelay<Void> { get }
    
    func getCurrentTimeLimit() -> TimeInterval?
    func getCurrentSelectedApps() -> FamilyActivitySelection?
}

protocol LockService: AnyObject {
    var input: LockServiceInput { get }
    var output: LockServiceOutput { get }
}

final class LockServiceImpl: LockService, LockServiceInput, LockServiceOutput {
    var input: LockServiceInput { self }
    var output: LockServiceOutput { self }

    private let appSettingsRepository: AppSettingsRepository
    private let eventManager: EventManager
    private let deviceActivityCenter = DeviceActivityCenter()

    init(appSettingsRepository: AppSettingsRepository, eventManager: EventManager) {
        self.appSettingsRepository = appSettingsRepository
        self.eventManager = eventManager
    }

    //    Output
    let errorOccured: PublishRelay<ErrorPresentable> = .init()

    let dayDataSaved: PublishRelay<Void> = .init()
    
    func getCurrentTimeLimit() -> Double? {
        appSettingsRepository.output.getDayData(for: Date())?.timeLimit
    }

    func getCurrentSelectedApps() -> FamilyActivitySelection? {
        appSettingsRepository.output.getDayData(for: Date())?.selectedApps
    }

    //    Input
    func update(selectedApps: FamilyActivitySelection, timeLimit: TimeInterval) {
        let dayData = DayData(
            date: Date().getDate(),
            selectedApps: selectedApps,
            timeLimit: timeLimit,
            unlocks: 0,
            challengePolicy: appSettingsRepository.output.getChallengePolicy()
        )
        
        appSettingsRepository.input.set(dayData: dayData)
        appSettingsRepository.input.set(shield: nil)
        appSettingsRepository.input.set(unlockSession: nil)
        appSettingsRepository.input.set(shieldUnlockState: .locked)
        
        switch SLLocker.shared.updateLock(dayData: dayData) {
        case .success:
            dayDataSaved.accept(())
        case let .failed(error):
            errorOccured.accept(PresentationError.using(error))
        }
    }
}

protocol ChallengeGateServiceInput: AnyObject {
    func requestUnlock()
    func startChallenge()
    func completeChallenge(source: UnlockSession.Source)
    func useSafetyFallback()
    func syncState()
}

protocol ChallengeGateServiceOutput: AnyObject {
    var errorOccured: PublishRelay<ErrorPresentable> { get }
    var unlockStateChanged: BehaviorRelay<ShieldUnlockState> { get }
    var unlockSessionChanged: BehaviorRelay<UnlockSession?> { get }

    func getPolicy() -> SitUpChallengePolicy
    func isUnlockedNow() -> Bool
    func canUseSafetyFallback() -> Bool
}

protocol ChallengeGateService: AnyObject {
    var input: ChallengeGateServiceInput { get }
    var output: ChallengeGateServiceOutput { get }
}

final class ChallengeGateServiceImpl: ChallengeGateService, ChallengeGateServiceInput, ChallengeGateServiceOutput {
    var input: ChallengeGateServiceInput { self }
    var output: ChallengeGateServiceOutput { self }

    private let appSettingsRepository: AppSettingsRepository
    private let managedSettingsStore = ManagedSettingsStore()
    private let expiryTimerQueue = DispatchQueue(label: "situpsis.unlock.expiry")
    private var expiryTimer: DispatchSourceTimer?

    init(appSettingsRepository: AppSettingsRepository) {
        self.appSettingsRepository = appSettingsRepository
        unlockStateChanged.accept(appSettingsRepository.output.getShieldUnlockState())
        unlockSessionChanged.accept(appSettingsRepository.output.getUnlockSession())
        syncState()
    }

    deinit {
        invalidateExpiryTimer()
    }

    // MARK: Output
    let errorOccured: PublishRelay<ErrorPresentable> = .init()
    let unlockStateChanged: BehaviorRelay<ShieldUnlockState> = .init(value: .locked)
    let unlockSessionChanged: BehaviorRelay<UnlockSession?> = .init(value: nil)

    func getPolicy() -> SitUpChallengePolicy {
        appSettingsRepository.output.getChallengePolicy()
    }

    func isUnlockedNow() -> Bool {
        guard let session = appSettingsRepository.output.getUnlockSession() else { return false }
        return session.isActive
    }

    func canUseSafetyFallback() -> Bool {
        let fallbackState = appSettingsRepository.output.getSafetyFallbackState()
        guard let lastUsedAt = fallbackState.lastUsedAt else { return true }
        let cooldown = TimeInterval(Constants.Settings.safetyCooldownMinutes * 60)
        return Date().timeIntervalSince(lastUsedAt) >= cooldown
    }

    // MARK: Input
    func requestUnlock() {
        setState(.challengePending)
    }

    func startChallenge() {
        setState(.inChallenge)
    }

    func completeChallenge(source: UnlockSession.Source) {
        let policy = getPolicy()
        unlock(forMinutes: policy.unlockMinutes, source: source)
    }

    func useSafetyFallback() {
        guard canUseSafetyFallback() else {
            errorOccured.accept(DomainError.error("Safety unlock is cooling down. Try again later."))
            return
        }

        guard unlock(forMinutes: Constants.Settings.safetyUnlockMinutes, source: .safetyFallback) else {
            return
        }

        appSettingsRepository.input.set(safetyFallbackState: .init(lastUsedAt: Date()))
    }

    func syncState() {
        let state = appSettingsRepository.output.getShieldUnlockState()
        guard let session = appSettingsRepository.output.getUnlockSession() else {
            invalidateExpiryTimer()
            unlockSessionChanged.accept(nil)
            if state == .unlockedWindow {
                setState(.locked)
                reapplyShieldIfNeeded()
            }
            return
        }

        if session.isActive {
            unlockSessionChanged.accept(session)
            setState(.unlockedWindow)
            managedSettingsStore.shield.reset()
            scheduleExpiryTimer(for: session)
            return
        }

        appSettingsRepository.input.set(unlockSession: nil)
        unlockSessionChanged.accept(nil)
        invalidateExpiryTimer()
        if state == .unlockedWindow {
            setState(.locked)
        }
        reapplyShieldIfNeeded()
    }
}

private extension ChallengeGateServiceImpl {
    @discardableResult
    func unlock(forMinutes minutes: Int, source: UnlockSession.Source) -> Bool {
        guard var dayData = appSettingsRepository.output.getDayData(for: Date().getDate()) else {
            errorOccured.accept(DomainError.error("Set up blocked apps and a time limit first."))
            return false
        }

        dayData.unlocks += 1

        let normalizedMinutes = max(1, minutes)
        let unlockThreshold = TimeInterval(normalizedMinutes * 60)
        if case let .failed(error) = SLLocker.shared.updateLock(dayData: dayData, unlockThreshold: unlockThreshold) {
            errorOccured.accept(PresentationError.using(error))
            return false
        }

        appSettingsRepository.input.set(dayData: dayData)
        appSettingsRepository.input.set(shield: nil)

        let now = Date()
        let expiresAt = now.addingTimeInterval(unlockThreshold)
        let session = UnlockSession(
            startedAt: now,
            completedAt: now,
            expiresAt: expiresAt,
            source: source
        )

        appSettingsRepository.input.set(unlockSession: session)
        unlockSessionChanged.accept(session)
        setState(.unlockedWindow)
        managedSettingsStore.shield.reset()
        scheduleExpiryTimer(for: session)
        return true
    }

    func setState(_ state: ShieldUnlockState) {
        appSettingsRepository.input.set(shieldUnlockState: state)
        unlockStateChanged.accept(state)
    }

    func reapplyShieldIfNeeded() {
        guard let shield = appSettingsRepository.output.getDayData(for: Date().getDate())?.selectedApps else {
            return
        }
        managedSettingsStore.shield.set(familyActivitySelection: shield)
    }

    func scheduleExpiryTimer(for session: UnlockSession) {
        invalidateExpiryTimer()
        let remaining = session.expiresAt.timeIntervalSinceNow
        guard remaining > 0 else {
            expireIfNeeded()
            return
        }

        let timer = DispatchSource.makeTimerSource(queue: expiryTimerQueue)
        timer.schedule(deadline: .now() + remaining, leeway: .seconds(1))
        timer.setEventHandler { [weak self] in
            DispatchQueue.main.async {
                self?.expireIfNeeded()
            }
        }
        expiryTimer = timer
        timer.resume()
    }

    func invalidateExpiryTimer() {
        expiryTimer?.setEventHandler {}
        expiryTimer?.cancel()
        expiryTimer = nil
    }

    func expireIfNeeded() {
        guard let session = appSettingsRepository.output.getUnlockSession() else {
            invalidateExpiryTimer()
            if appSettingsRepository.output.getShieldUnlockState() == .unlockedWindow {
                setState(.locked)
                reapplyShieldIfNeeded()
            }
            unlockSessionChanged.accept(nil)
            return
        }

        guard !session.isActive else {
            scheduleExpiryTimer(for: session)
            return
        }

        appSettingsRepository.input.set(unlockSession: nil)
        unlockSessionChanged.accept(nil)
        if appSettingsRepository.output.getShieldUnlockState() == .unlockedWindow {
            setState(.locked)
        }
        reapplyShieldIfNeeded()
        invalidateExpiryTimer()
    }
}
