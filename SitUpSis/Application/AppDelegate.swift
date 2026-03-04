//
//  AppDelegate.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-05-29.
//

import DeviceActivity
import IQKeyboardManagerSwift
import UIKit
import CoreData

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    private let appComponentsFactory: AppComponentsFactory = AppComponentsFactoryImpl()
    private lazy var dataComponentsFactory = appComponentsFactory.makeDataComponenentsFactory()
    private lazy var domainComponentsFactory = appComponentsFactory.makeDomainComponentsFactory()
    private lazy var presentationComponentsFactory = appComponentsFactory.makePresentationComponentsFactory()
    private lazy var challengeGateService = domainComponentsFactory.makeServiceFactory().makeChallengeGateService()
    private var appCoordinator: AppCoordinator?

    func application(_: UIApplication, didFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
//        Uncomment to clean up
//        dataComponentsFactory.makeKeyValueStorage().cleanUp()
        
        configureLocalSettings()
        configureKeyboardManager()
        startReachabilityManager()
        challengeGateService.input.syncState()
        configureAppCoordinator()
        
        return true
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        challengeGateService.input.syncState()
        appCoordinator?.showWeeklyReportIfNeeded()
    }
    
    private func configureLocalSettings() {
        let appSettingsService = domainComponentsFactory.makeServiceFactory().makeAppSettingsService()
        appSettingsService.input.checkReset()
    }
    
    private func configureAppCoordinator() {
        appCoordinator = AppCoordinator(
            serviceFactory: appComponentsFactory.makeDomainComponentsFactory().makeServiceFactory(),
            appCoordinatorsFactory: appComponentsFactory.makePresentationComponentsFactory().makeApplicationCoordinatorFactory(),
            modulesFactory: appComponentsFactory.makePresentationComponentsFactory().makeApplicationModulesFactory()
        )

        makeWindow()
        appCoordinator?.start()
    }
    
    private func makeWindow() {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.makeKeyAndVisible()
    }

    private func configureKeyboardManager() {
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        IQKeyboardManager.shared.toolbarDoneBarButtonItemText = SLTexts.Keyboard.Toolbar.done.localized()
        IQKeyboardManager.shared.shouldShowToolbarPlaceholder = false
        IQKeyboardManager.shared.disabledToolbarClasses = []
        IQKeyboardManager.shared.previousNextDisplayMode = .alwaysHide
    }

    private func startReachabilityManager() {
        let helpersFactory = appComponentsFactory.makeHelpersFactory()
        let reachabilityManager = helpersFactory.makeReachabilityManager()
        reachabilityManager.input.start()
    }
}
