//
//  FastingState.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

struct FastingState: Codable {
    let isActive: Bool
    let planRawValue: String
    let startDate: Date?
    let targetDuration: TimeInterval

    static let empty = FastingState(
        isActive: false,
        planRawValue: "16:8",
        startDate: nil,
        targetDuration: 0
    )

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        SharedConstants.appGroupDefaults?.set(data, forKey: SharedConstants.fastingStateKey)
        SharedConstants.appGroupDefaults?.synchronize()
    }

    static func load() -> FastingState {
        guard let data = SharedConstants.appGroupDefaults?.data(forKey: SharedConstants.fastingStateKey),
              let state = try? JSONDecoder().decode(FastingState.self, from: data)
        else {
            return .empty
        }
        return state
    }
}
