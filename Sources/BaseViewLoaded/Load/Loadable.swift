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
}
