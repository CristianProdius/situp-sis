//
//  DayData.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2024-01-07.
//

import Foundation
import CoreData
import FamilyControls

struct DayData: Codable {
    var date: Date
    var selectedApps: FamilyActivitySelection
    var timeLimit: TimeInterval
    var unlocks: Int = 0
    var challengePolicy: SitUpChallengePolicy = .defaultPolicy
}

extension DayData {
    private enum CodingKeys: String, CodingKey {
        case date
        case selectedApps
        case timeLimit
        case unlocks
        case challengePolicy
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        date = try container.decode(Date.self, forKey: .date)
        selectedApps = try container.decode(FamilyActivitySelection.self, forKey: .selectedApps)
        timeLimit = try container.decode(TimeInterval.self, forKey: .timeLimit)
        unlocks = try container.decodeIfPresent(Int.self, forKey: .unlocks) ?? 0
        challengePolicy = try container.decodeIfPresent(SitUpChallengePolicy.self, forKey: .challengePolicy) ?? .defaultPolicy
    }
}

struct SitUpChallengePolicy: Codable, Equatable {
    var repsRequired: Int
    var unlockMinutes: Int
    var minPoseConfidence: Double
    var maxIdleSeconds: TimeInterval

    static let defaultPolicy = SitUpChallengePolicy(
        repsRequired: Constants.Settings.sitUpRepGoal,
        unlockMinutes: Constants.Settings.unlockMinutes,
        minPoseConfidence: Constants.Settings.sitUpMinPoseConfidence,
        maxIdleSeconds: Constants.Settings.sitUpMaxIdleSeconds
    )
}

struct UnlockSession: Codable, Equatable {
    enum Source: String, Codable {
        case sitUpChallenge
        case safetyFallback
    }

    var startedAt: Date
    var completedAt: Date
    var expiresAt: Date
    var source: Source

    var isActive: Bool {
        Date() < expiresAt
    }
}

enum ShieldUnlockState: String, Codable {
    case locked
    case challengePending
    case inChallenge
    case unlockedWindow
}

struct SafetyFallbackState: Codable, Equatable {
    var lastUsedAt: Date?
}
