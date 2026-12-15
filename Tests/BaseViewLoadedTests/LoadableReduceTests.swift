//
//  LoadableReduceTests.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 15/12/2026.
//

import Foundation
import Testing

@testable import BaseViewLoaded

@Suite("Loadable.reduce")

struct LoadableReduceTests {
    
    private let timeIntervalStart = Date(timeIntervalSince1970: 0)
    private let timeIntervalEnd = Date(timeIntervalSince1970: 60)

    @Test("Transactions table", arguments: TransitionSingleton.shared.getAllTransitions())
    func transition(_ transition: Transition) {
        let next = transition.from.reduce(transition.event)
        #expect(next?.caseName == transition.to)
        #expect(next?.value == transition.value)
    }

    @Test("succeed save the date")
    func succeedStoresDate() {
        let next = Loadable<[String]>.loading(previous: nil).reduce(.finish(.success([TransitionSingleton.Constants.succeedString]), at: timeIntervalEnd))
        #expect(next?.current?.updatedAt == TransitionSingleton.shared.getTimeIntervalEnd())
    }

    @Test("fail keep the error")
    func failKeepsError() {
        let next = Loadable<[String]>.loading(previous: TransitionSingleton.Constants.oldLoaded).reduce(TransitionSingleton.Constants.failTimeIntervalEnd)
        #expect(next?.error is TransitionSingleton.FailedError)
    }

    @Test("Empty List .loaded")
    func emptyIsStillLoaded() {
        let next = Loadable<[String]>.loading(previous: nil).reduce(.finish(.success([]), at: timeIntervalEnd))
        #expect(next?.caseName == TransitionSingleton.Constants.loadedString)
        #expect(next?.value == [])
    }

    @Test("isStale compare with the date")
    func staleness() {
        #expect(TransitionSingleton.Constants.oldLoaded.isStale(after: 30, now: timeIntervalEnd))
        #expect(!TransitionSingleton.Constants.oldLoaded.isStale(after: 120, now:timeIntervalEnd))
    }
}
