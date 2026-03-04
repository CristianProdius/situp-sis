//
//  ShieldConfigurationExtension.swift
//  SLShieldConfiguration
//
//  Created by Daniyar Kurmanbayev on 2023-09-24.
//

import ManagedSettings
import ManagedSettingsUI
import UIKit
import RxSwift
import RxCocoa

class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    private let dataComponentsFactory: DataComponentsFactory = DataComponentsFactoryImpl()
    private lazy var repository: Repository = dataComponentsFactory.makeRepository()
    
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding application: Application, in _: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain, in _: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }
    
    private func makeShieldConfiguration() -> ShieldConfiguration {
        guard let shield = repository.getShield()
        else { return makeShieldConfiguration(state: .lock) }
        let unlockState = repository.getShieldUnlockState()
        let unlockSession = repository.getUnlockSession()
        var timeValue: TimeInterval?
        var secondaryButtonTitle: String?
        
        switch shield.state {
        case .remind:
            if let dayData = repository.getDayData() {
                timeValue = dayData.timeLimit - shield.threshold
            }
            secondaryButtonTitle = nil
        case .lock:
            switch unlockState {
            case .challengePending:
                secondaryButtonTitle = "Open SitUp Sis"
            case .inChallenge:
                secondaryButtonTitle = "Finish Sit-Up Challenge"
            case .unlockedWindow:
                if let unlockSession, unlockSession.isActive {
                    timeValue = max(0, unlockSession.expiresAt.timeIntervalSinceNow)
                    secondaryButtonTitle = nil
                } else {
                    secondaryButtonTitle = "Do Sit-Ups to Unlock"
                }
            case .locked:
                secondaryButtonTitle = "Do Sit-Ups to Unlock"
            }
        }
        
        return makeShieldConfiguration(
            state: shield.state,
            timeValue: timeValue,
            secondaryButtonTitle: secondaryButtonTitle
        )
    }
    
    private func makeShieldConfiguration(
        state: SLShield.State,
        timeValue: TimeInterval? = nil,
        secondaryButtonTitle: String? = nil
    ) -> ShieldConfiguration {
        let secondaryLabel: ShieldConfiguration.Label?
        if state == .lock {
            let text = secondaryButtonTitle ?? state.getSecondaryButtonTitle(with: TimeInterval(Constants.Settings.unlockMinutes*60))
            secondaryLabel = .init(text: text, color: SLColors.white.getColor() ?? .white)
        } else {
            secondaryLabel = nil
        }

        return ShieldConfiguration(
            backgroundBlurStyle: .regular,
            backgroundColor: UIColor.random(),
            icon: SLImages.getEmoji(.allCases.randomElement()!),
            title: .init(
                text: SLTexts.Shield.title.localized(),
                color: SLColors.white.getColor() ?? .white
            ),
            subtitle: .init(
                text: state.getSubtitle(with: timeValue),
                color: SLColors.white.getColor() ?? .white
            ),
            primaryButtonLabel: .init(
                text: state.getPrimaryButtonTitle(),
                color: SLColors.black.getColor() ?? .black
            ),
            primaryButtonBackgroundColor: SLColors.white.getColor(),
            secondaryButtonLabel: secondaryLabel
        )
    }
}
