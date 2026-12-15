//
//  TransitionSingleton.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 14/12/2026.
//

import Foundation
import Observation
@testable import BaseViewLoaded

struct TransitionSingleton: Sendable {
    static let shared = TransitionSingleton()
    private init() {}
    
    struct Constants {
        static let timeIntervalStart = Date(timeIntervalSince1970: 0)
        static let timeIntervalEnd = Date(timeIntervalSince1970: 60)
        static let oldString = "old"
        static let loadingString = "loading"
        static let loadedString = "loaded"
        static let succeedString = "succeed"
        static let failedString = "failed"
        static let idleString = "idle"
        static let newString = "new"
        static let oldLoaded = Loaded(value: [oldString], updatedAt: timeIntervalStart)
        static let suceedTimeIntervalEnd = LoadEvent.finish(.success([succeedString]), at: timeIntervalEnd)
        static let suceedNewTimeIntervalEnd = LoadEvent.finish(.success([newString]), at: timeIntervalEnd)
        static let failTimeIntervalEnd = LoadEvent<[String]>.finish(.failure(FailedError()), at: timeIntervalEnd)
    }
    
    struct FailedError: Error {}
    
    func getTimeIntervalStart() -> Date {
        Constants.timeIntervalStart
    }
    
    func getTimeIntervalEnd() -> Date {
        Constants.timeIntervalEnd
    }
    
    func getAllTransitions() -> [Transition] {
        [
            // idle
            .init(from: .idle, event: .start, to: Constants.loadingString),
            .init(from: .idle, event: Constants.suceedTimeIntervalEnd),
            .init(from: .idle, event: Constants.failTimeIntervalEnd),
            .init(from: .idle, event: .cancel),
            .init(from: .idle, event: .reset, to: Constants.idleString),
            
            // loading without data
            .init(from: .loading(previous: nil), event: .start, to: Constants.loadingString),
            .init(from: .loading(previous: nil), event: Constants.suceedNewTimeIntervalEnd, to: Constants.loadedString, value: [Constants.newString]),
            .init(from: .loading(previous: nil), event: Constants.failTimeIntervalEnd, to: Constants.failedString),
            .init(from: .loading(previous: nil), event: .cancel, to: Constants.idleString),
            .init(from: .loading(previous: nil), event: .reset, to: Constants.idleString),
            
            // loading with data
            .init(from: .loading(previous: Constants.oldLoaded), event: .start, to: Constants.loadingString, value: [Constants.oldString]),
            .init(from: .loading(previous: Constants.oldLoaded), event: Constants.suceedNewTimeIntervalEnd, to: Constants.loadedString, value: [Constants.newString]),
            .init(from: .loading(previous: Constants.oldLoaded), event: Constants.failTimeIntervalEnd, to: Constants.failedString, value: [Constants.oldString]),
            .init(from: .loading(previous: Constants.oldLoaded), event: .cancel, to: Constants.loadedString,  value: [Constants.oldString]),
            .init(from: .loading(previous: Constants.oldLoaded), event: .reset, to: Constants.idleString),
            
            // loaded
            .init(from: .loaded(Constants.oldLoaded), event: .start, to: Constants.loadingString, value: [Constants.oldString]),
            .init(from: .loaded(Constants.oldLoaded), event: Constants.suceedNewTimeIntervalEnd),
            .init(from: .loaded(Constants.oldLoaded), event: Constants.failTimeIntervalEnd),
            .init(from: .loaded(Constants.oldLoaded), event: .cancel),
            .init(from: .loaded(Constants.oldLoaded), event: .reset, to: Constants.idleString),
            
            // failed without data
            .init(from: .failed(FailedError(), previous: nil), event: .start,  to: Constants.loadingString),
            .init(from: .failed(FailedError(), previous: nil), event: .cancel),
            .init(from: .failed(FailedError(), previous: nil), event: .reset,  to: Constants.idleString),
            
            // failed with data
            .init(from: .failed(FailedError(), previous: Constants.oldLoaded), event: .start, to: Constants.loadingString, value: [Constants.oldString]),
            .init(from: .failed(FailedError(), previous: Constants.oldLoaded), event: Constants.suceedNewTimeIntervalEnd),
            .init(from: .failed(FailedError(), previous: Constants.oldLoaded), event: Constants.failTimeIntervalEnd),
            .init(from: .failed(FailedError(), previous: Constants.oldLoaded), event: .cancel),
            .init(from: .failed(FailedError(), previous: Constants.oldLoaded), event: .reset, to: Constants.idleString),
        ]
    }
}
