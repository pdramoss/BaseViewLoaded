//
//  Loaded.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 14/12/2026.
//

import Foundation
import Observation

public struct Loaded<Value: Sendable>: Sendable {
    public var value: Value
    public var updatedAt: Date

    public init(value: Value, updatedAt: Date) {
        self.value = value
        self.updatedAt = updatedAt
    }

    public func isStale(after interval: TimeInterval, now: Date = .now) -> Bool {
        now.timeIntervalSince(updatedAt) > interval
    }
}

extension Loaded: Equatable where Value: Equatable {}
