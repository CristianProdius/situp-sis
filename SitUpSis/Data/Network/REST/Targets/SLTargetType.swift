//
//  SLTargetType.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-05-29.
//

import Foundation
import Moya

protocol SLTargetType: TargetType {
    var sendAuthToken: Bool { get }
}
