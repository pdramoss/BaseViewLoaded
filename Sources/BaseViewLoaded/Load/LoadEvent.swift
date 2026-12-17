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
    case finish(Result<Value, any Error>, at: Date)
    case cancel
    case reset
}
