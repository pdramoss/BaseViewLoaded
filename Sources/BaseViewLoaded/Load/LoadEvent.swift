//
//  LoadEvent.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 14/12/2026.
//

import Foundation
import Observation

public enum LoadEvent<Value: Sendable>: Sendable {
    case start
    case succeed(Value, at: Date)
    case fail(any Error)
    case cancel
    case reset
}
