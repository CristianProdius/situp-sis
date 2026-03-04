//
//  ShieldActionExtension.swift
//  SLShieldAction
//
//  Created by Daniyar Kurmanbayev on 2023-09-24.
//

import ManagedSettings
import WebKit

// Override the functions below to customize the shield actions used in various situations.
// The system provides a default response for any functions that your subclass doesn't override.
// Make sure that your class name matches the NSExtensionPrincipalClass in your Info.plist.
class ShieldActionExtension: ShieldActionDelegate {
    private let dataComponentsFactory: DataComponentsFactory = DataComponentsFactoryImpl()
    private lazy var repository: Repository = dataComponentsFactory.makeRepository()
    private let store = ManagedSettingsStore()
    
    override func handle(action: ShieldAction, for _: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        handle(action: action, completionHandler: completionHandler)
    }

    override func handle(action: ShieldAction, for _: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        handle(action: action, completionHandler: completionHandler)
    }

    override func handle(action: ShieldAction, for _: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        handle(action: action, completionHandler: completionHandler)
    }
}

extension ShieldActionExtension {
    private func handle(action: ShieldAction, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        guard let shield = repository.getShield() else {
            completionHandler(.close)
            return
        }
        
        switch action {
        case .primaryButtonPressed:
            switch shield.state {
            case .remind:
                store.shield.reset()
                completionHandler(.defer)
            case .lock:
                completionHandler(.close)
            }
        case .secondaryButtonPressed:
            switch shield.state {
            case .remind:
                completionHandler(.defer)
            case .lock:
                repository.set(shieldUnlockState: .challengePending)
                completionHandler(.close)
            }
        @unknown default:
            fatalError()
        }
    }
}
