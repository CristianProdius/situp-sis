//
//  SLSettingsType.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-09-27.
//

import Foundation

enum SLSettingsType {
    case setUp
    case full

    var sections: [SLSettingsSection] {
        switch self {
        case .full: return [.settings(self), .feedback]
        case .setUp: return [.settings(self)]
        }
    }
}
