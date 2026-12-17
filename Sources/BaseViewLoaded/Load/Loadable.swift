//
//  Loadable.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 14/12/2026.
//

import Foundation
import Observation

public enum Loadable<Value: Sendable>: Sendable {
    case idle
    case loading(previous: Loaded<Value>? = nil)
    case loaded(Loaded<Value>)
    case failed(any Error, previous: Loaded<Value>? = nil)
}

extension Loadable {
    
    public var value: Value? { current?.value }
    
    public var current: Loaded<Value>? {
        switch self {
        case .idle: nil
        case .loading(let previous): previous
        case .loaded(let loaded): loaded
        case .failed(_, let previous): previous
        }
    }
    
    public var isLoading: Bool {
        switch self {
        case .loading: true
        default: false
        }
    }
    
    public var error: (any Error)? {
        switch self {
        case .failed(let error, _): error
        default: nil
        }
    }
    
    public func reduce(_ event: LoadEvent<Value>) -> Loadable? {
        switch (self, event) {
        case (_, .start):
                .loading(previous: current)
        case (.loading, .finish(.success(let value), let date)):
                .loaded(Loaded(value: value, updatedAt: date))
        case (.loading(let previous), .finish(.failure(let error), _)):
                .failed(error, previous: previous)
        case (.loading(let previous), .cancel):
            previous.map { .loaded($0) } ?? .idle
        case (_, .reset):
                .idle
        default:
            nil
        }
    }

    /// Applies `event` to this phase in place and notifies `send` about the transition.
    ///
    /// The closure is only called when the event is valid for the current phase,
    /// receiving the event that was handled and the resulting phase.
    /// Invalid events leave the phase unchanged and the closure is not called.
    ///
    /// - Returns: `true` if the phase changed, `false` if the event was ignored.
    @discardableResult
    public mutating func send(_ event: LoadEvent<Value>,
                              _ send: (_ event: LoadEvent<Value>, _ phase: Loadable) -> Void = { _, _ in }) -> Bool {
        guard let next = reduce(event) else { return false }
        self = next
        send(event, next)
        return true
    }
}
