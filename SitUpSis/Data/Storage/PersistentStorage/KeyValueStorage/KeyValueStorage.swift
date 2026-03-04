//
//  KeyValueStorage.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-05-29.
//

import FamilyControls
import Foundation
import RxCocoa
import RxSwift

//  TODO: Make all observable

enum KeyValueStorageKey: String, StorageKey, Equatable, CaseIterable {
    case resetVersions
    case onbardingShown
    case dayData
    case progressDate
    case currentWeek
    case shield
    case unlockSession
    case shieldUnlockState
    case challengePolicy
    case safetyFallbackState
    case pushNotificationsEnabled

    public var value: String { return rawValue }
}

protocol KeyValueStorage {
    var resetVersions: [String] { get }
    var onbardingShown: Bool { get }
    var progressDate: Date? { get }
    var progressDateObservable: PublishRelay<Date?> { get }
    var currentWeek: Date? { get }
    var shield: SLShield? { get }
    var unlockSession: UnlockSession? { get }
    var shieldUnlockState: ShieldUnlockState { get }
    var challengePolicy: SitUpChallengePolicy { get }
    var safetyFallbackState: SafetyFallbackState { get }
    var pushNotificationsEnabled: Bool { get }
    func getDayData() -> [DayData]
    func getDayData(for date: Date) -> DayData?

    func persist(resetVersions: [String])
    func persist(onbardingShown: Bool)
    func persist(dayData: DayData)
    func persist(progressDate: Date)
    func persist(currentWeek: Date)
    func persist(shield: SLShield?)
    func persist(unlockSession: UnlockSession?)
    func persist(shieldUnlockState: ShieldUnlockState)
    func persist(challengePolicy: SitUpChallengePolicy)
    func persist(safetyFallbackState: SafetyFallbackState)
    func persist(pushNotificationsEnabled: Bool)

    func cleanUp(key: KeyValueStorageKey)
    func cleanUp()
}

final class KeyValueStorageImpl: KeyValueStorage {
    private let disposeBag = DisposeBag()
    private let storageProvider: UserDefaults = .init(suiteName: Constants.SharedStorage.appGroup) ?? .standard
    private let encoder = PropertyListEncoder()
    private let decoder = PropertyListDecoder()

    public init() {
        bind()
    }

    private func bind() {
        storageProvider.rx
            .observe(Date.self, KeyValueStorageKey.progressDate.value)
            .debounce(.milliseconds(1), scheduler: MainScheduler.asyncInstance)
            .bind(to: progressDateObservable)
            .disposed(by: disposeBag)
    }
    
    var resetVersions: [String] {
        storageProvider.array(forKey: KeyValueStorageKey.resetVersions.value) as? [String] ?? []
    }

    var onbardingShown: Bool {
        storageProvider.bool(forKey: KeyValueStorageKey.onbardingShown.value)
    }

    var progressDate: Date? {
        storageProvider.object(forKey: KeyValueStorageKey.progressDate.value) as? Date
    }

    let progressDateObservable: PublishRelay<Date?> = .init()

    var currentWeek: Date? {
        storageProvider.object(forKey: KeyValueStorageKey.currentWeek.value) as? Date
    }
    
    var shield: SLShield? {
        guard let data = storageProvider.data(forKey: KeyValueStorageKey.shield.value)
        else { return nil }

        return try? decoder.decode(
            SLShield.self,
            from: data
        )
    }

    var unlockSession: UnlockSession? {
        guard let data = storageProvider.data(forKey: KeyValueStorageKey.unlockSession.value)
        else { return nil }

        return try? decoder.decode(
            UnlockSession.self,
            from: data
        )
    }

    var shieldUnlockState: ShieldUnlockState {
        guard let data = storageProvider.data(forKey: KeyValueStorageKey.shieldUnlockState.value),
              let state = try? decoder.decode(
                ShieldUnlockState.self,
                from: data
              )
        else { return .locked }

        return state
    }

    var challengePolicy: SitUpChallengePolicy {
        guard let data = storageProvider.data(forKey: KeyValueStorageKey.challengePolicy.value),
              let policy = try? decoder.decode(
                SitUpChallengePolicy.self,
                from: data
              )
        else { return .defaultPolicy }

        return policy
    }

    var safetyFallbackState: SafetyFallbackState {
        guard let data = storageProvider.data(forKey: KeyValueStorageKey.safetyFallbackState.value),
              let state = try? decoder.decode(
                SafetyFallbackState.self,
                from: data
              )
        else { return .init(lastUsedAt: nil) }

        return state
    }
    
    var pushNotificationsEnabled: Bool {
        storageProvider.bool(forKey: KeyValueStorageKey.pushNotificationsEnabled.value)
    }
    
    func getDayData() -> [DayData] {
        guard let data = storageProvider.data(forKey: KeyValueStorageKey.dayData.value)
        else { return [] }
        
        let objects = try? decoder.decode(
            [DayData].self,
            from: data
        )
        
        return objects ?? []
    }
    
//    TODO: Move to repository
    func getDayData(for date: Date) -> DayData? {
        getDayData().filter({ $0.date <= date.getDate() }).sorted(by: { $0.date > $1.date }).first
    }

    func persist(resetVersions: [String]) {
        storageProvider.set(resetVersions, forKey: KeyValueStorageKey.resetVersions.value)
    }
    
    func persist(onbardingShown: Bool) {
        storageProvider.set(onbardingShown, forKey: KeyValueStorageKey.onbardingShown.value)
    }
    
//    TODO: Move to repository
    func persist(dayData: DayData) {
        var dayData = dayData
        dayData.date = dayData.date.getDate()
        
        var objects = [DayData]()
        
        if let data = storageProvider.data(forKey: KeyValueStorageKey.dayData.value) {
            objects = (try? decoder.decode([DayData].self, from: data)) ?? []
        }
        
        if let index = objects.firstIndex(where: { $0.date == dayData.date }) {
            objects.remove(at: index)
            objects.insert(dayData, at: index)
        } else {
            objects.append(dayData)
            objects.sort(by: { $0.date > $1.date })
        }
        
        storageProvider.set(
            try? encoder.encode(objects),  
            forKey: KeyValueStorageKey.dayData.value
        )
    }

    func persist(progressDate: Date) {
        storageProvider.set(progressDate, forKey: KeyValueStorageKey.progressDate.value)
    }

    func persist(currentWeek: Date) {
        storageProvider.set(currentWeek, forKey: KeyValueStorageKey.currentWeek.value)
    }
    
    func persist(shield: SLShield?) {
        storageProvider.set(
            try? encoder.encode(shield),
            forKey: KeyValueStorageKey.shield.value
        )
    }

    func persist(unlockSession: UnlockSession?) {
        storageProvider.set(
            try? encoder.encode(unlockSession),
            forKey: KeyValueStorageKey.unlockSession.value
        )
    }

    func persist(shieldUnlockState: ShieldUnlockState) {
        storageProvider.set(
            try? encoder.encode(shieldUnlockState),
            forKey: KeyValueStorageKey.shieldUnlockState.value
        )
    }

    func persist(challengePolicy: SitUpChallengePolicy) {
        storageProvider.set(
            try? encoder.encode(challengePolicy),
            forKey: KeyValueStorageKey.challengePolicy.value
        )
    }

    func persist(safetyFallbackState: SafetyFallbackState) {
        storageProvider.set(
            try? encoder.encode(safetyFallbackState),
            forKey: KeyValueStorageKey.safetyFallbackState.value
        )
    }
    
    func persist(pushNotificationsEnabled: Bool) {
        storageProvider.set(pushNotificationsEnabled, forKey: KeyValueStorageKey.pushNotificationsEnabled.value)
    }

    func cleanUp(key: KeyValueStorageKey) {
        storageProvider.set(nil, forKey: key.value)
    }
    
    func cleanUp() {
        storageProvider.removePersistentDomain(forName: Constants.SharedStorage.appGroup)
        storageProvider.synchronize()
    }
}

extension KeyValueStorageImpl {
    func makeString(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "YY/MM/dd"
        return dateFormatter.string(from: date)
    }
}
