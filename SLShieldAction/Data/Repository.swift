//
//  Repository.swift
//  SLShieldAction
//
//  Created by Daniyar Kurmanbayev on 2023-11-30.
//

import Foundation
import FamilyControls

protocol Repository: AnyObject {
    func getShield() -> SLShield?
    func set(shield: SLShield?)
    func getDayData(for date: Date) -> DayData?
    func set(dayData: DayData)
    func getUnlockSession() -> UnlockSession?
    func set(unlockSession: UnlockSession?)
    func getShieldUnlockState() -> ShieldUnlockState
    func set(shieldUnlockState: ShieldUnlockState)
}

final class RepositoryImpl: Repository {
    private let keyValueStorage: KeyValueStorage
    
    init(keyValueStorage: KeyValueStorage) {
        self.keyValueStorage = keyValueStorage
    }
    
    func getShield() -> SLShield? {
        keyValueStorage.shield
    }
    
    func set(shield: SLShield?) {
        keyValueStorage.persist(shield: shield)
    }
    
    func getDayData(for date: Date) -> DayData? {
        keyValueStorage.getDayData(for: date)
    }
    
    func set(dayData: DayData) {
        keyValueStorage.persist(dayData: dayData)
    }

    func getUnlockSession() -> UnlockSession? {
        keyValueStorage.unlockSession
    }

    func set(unlockSession: UnlockSession?) {
        keyValueStorage.persist(unlockSession: unlockSession)
    }

    func getShieldUnlockState() -> ShieldUnlockState {
        keyValueStorage.shieldUnlockState
    }

    func set(shieldUnlockState: ShieldUnlockState) {
        keyValueStorage.persist(shieldUnlockState: shieldUnlockState)
    }
}
