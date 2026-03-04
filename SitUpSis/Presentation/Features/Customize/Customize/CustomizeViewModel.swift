//
//  CustomizeViewModel.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-09-19.
//

import Foundation
import RxCocoa
import RxSwift

//  TODO: Update settings values when after set up

protocol CustomizeViewModelInput: AnyObject {
    func load()
    func openChallenge()
}

protocol CustomizeViewModelOutput: AnyObject {
    var settingViewModel: SLSettingsViewModel { get }
    var startFeedback: PublishRelay<Void> { get }
    var startModifySettings: PublishRelay<Void> { get }
    var startChallenge: PublishRelay<Void> { get }
    var challengeStatusText: BehaviorRelay<String> { get }
}

protocol CustomizeViewModel: AnyObject {
    var input: CustomizeViewModelInput { get }
    var output: CustomizeViewModelOutput { get }
}

final class CustomizeViewModelImpl: CustomizeViewModel, CustomizeViewModelInput, CustomizeViewModelOutput {
    var input: CustomizeViewModelInput { self }
    var output: CustomizeViewModelOutput { self }

    private let lockService: LockService
    private let challengeGateService: ChallengeGateService
    private let pushNotificationsService: PushNotificationsService

    private let disposeBag = DisposeBag()
    private var countdownDisposeBag = DisposeBag()

    init(lockService: LockService,
         challengeGateService: ChallengeGateService,
         pushNotificationsService: PushNotificationsService) {
        self.lockService = lockService
        self.challengeGateService = challengeGateService
        self.pushNotificationsService = pushNotificationsService

        bindSettingsViewModel()
        bindChallengeService()
    }

//    Output
    lazy var settingViewModel: SLSettingsViewModel = SLSettingsViewModelImpl(type: .full,
                                                                             lockService: lockService,
                                                                             pushNotificationsService: pushNotificationsService)
    let startFeedback: PublishRelay<Void> = .init()
    let startModifySettings: PublishRelay<Void> = .init()
    let startChallenge: PublishRelay<Void> = .init()
    let challengeStatusText: BehaviorRelay<String> = .init(value: "Sit-up challenge is ready")

//    Input
    func load() {
        challengeGateService.input.syncState()
    }

    func openChallenge() {
        challengeGateService.input.requestUnlock()
        startChallenge.accept(())
    }
}

extension CustomizeViewModelImpl {
    private func bindSettingsViewModel() {
        settingViewModel.output.feedbackSelected
            .bind(to: startFeedback)
            .disposed(by: disposeBag)
        
        settingViewModel.output.startModifySettings
            .bind(to: startModifySettings)
            .disposed(by: disposeBag)
    }

    private func bindChallengeService() {
        challengeGateService.output.unlockStateChanged
            .subscribe(onNext: { [weak self] state in
                self?.bindCountdownIfNeeded(for: state)
                self?.refreshChallengeStatus()
            })
            .disposed(by: disposeBag)

        challengeGateService.output.unlockSessionChanged
            .subscribe(onNext: { [weak self] _ in
                self?.refreshChallengeStatus()
            })
            .disposed(by: disposeBag)
    }

    private func refreshChallengeStatus() {
        let state = challengeGateService.output.unlockStateChanged.value
        challengeStatusText.accept(makeChallengeStatusText(state: state))
    }

    private func makeChallengeStatusText(state: ShieldUnlockState) -> String {
        switch state {
        case .locked:
            return "Locked: start your sit-up set to unlock."
        case .challengePending:
            return "Challenge ready: tap to begin."
        case .inChallenge:
            return "In challenge: keep going."
        case .unlockedWindow:
            if let session = challengeGateService.output.unlockSessionChanged.value, session.isActive {
                let remaining = max(0, Int(session.expiresAt.timeIntervalSinceNow.rounded()))
                return "Unlocked: \(remaining / 60)m \(remaining % 60)s left"
            }
            return "Unlocked window ended."
        }
    }

    private func bindCountdownIfNeeded(for state: ShieldUnlockState) {
        countdownDisposeBag = DisposeBag()
        guard state == .unlockedWindow else { return }

        Observable<Int>.interval(.seconds(1), scheduler: MainScheduler.instance)
            .subscribe(onNext: { [weak self] _ in
                self?.refreshChallengeStatus()
            })
            .disposed(by: countdownDisposeBag)
    }
}
