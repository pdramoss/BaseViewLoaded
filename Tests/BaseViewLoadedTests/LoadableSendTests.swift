//
//  LoadableSendTests.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 17/12/2026.
//

import Foundation
import Testing

@testable import BaseViewLoaded

@Suite("Loadable.send")
struct LoadableSendTests {

    private let timeIntervalEnd = TransitionSingleton.shared.getTimeIntervalEnd()

    @Test("Transactions table", arguments: TransitionSingleton.shared.getAllTransitions())
    func transition(_ transition: Transition) {
        var phase = transition.from
        var received: [(event: String, phase: String)] = []

        let changed = phase.send(transition.event) { event, newPhase in
            received.append((event.name, newPhase.caseName))
        }

        if let to = transition.to {
            // Valid event: state changes and the closure is called once with the new phase
            #expect(changed)
            #expect(phase.caseName == to)
            #expect(phase.value == transition.value)
            #expect(received.count == 1)
            #expect(received.first?.event == transition.event.name)
            #expect(received.first?.phase == to)
        } else {
            // Invalid event: state stays the same and the closure is never called
            #expect(!changed)
            #expect(phase.caseName == transition.from.caseName)
            #expect(phase.value == transition.from.value)
            #expect(received.isEmpty)
        }
    }

    @Test("Closure records the full transition history")
    func recordsTransitionHistory() {
        var phase: Loadable<[String]> = .idle
        var history: [String] = []
        let record: (LoadEvent<[String]>, Loadable<[String]>) -> Void = { event, newPhase in
            history.append("\(event.name) → \(newPhase.caseName)")
        }

        phase.send(.start, record)
        phase.send(.finish(.success(["a"]), at: timeIntervalEnd), record)
        phase.send(.cancel, record)   // ignored: loaded + cancel is not valid
        phase.send(.reset, record)

        #expect(history == ["start → loading", "finish → loaded", "reset → idle"])
        #expect(phase.caseName == TransitionSingleton.Constants.idleString)
    }

    @Test("Closure receives the loaded value and date")
    func closureReceivesLoadedValue() {
        var phase: Loadable<[String]> = .loading(previous: nil)
        var received: Loaded<[String]>?

        phase.send(TransitionSingleton.Constants.suceedNewTimeIntervalEnd) { _, newPhase in
            received = newPhase.current
        }

        #expect(received?.value == [TransitionSingleton.Constants.newString])
        #expect(received?.updatedAt == timeIntervalEnd)
    }

    @Test("Closure receives the error and keeps the previous data")
    func closureReceivesFailure() {
        var phase: Loadable<[String]> = .loading(previous: TransitionSingleton.Constants.oldLoaded)
        var receivedError: (any Error)?
        var receivedPrevious: [String]?

        phase.send(TransitionSingleton.Constants.failTimeIntervalEnd) { _, newPhase in
            receivedError = newPhase.error
            receivedPrevious = newPhase.value
        }

        #expect(receivedError is TransitionSingleton.FailedError)
        #expect(receivedPrevious == [TransitionSingleton.Constants.oldString])
    }

    @Test("Send without closure still changes the state")
    func sendWithoutClosure() {
        var phase: Loadable<[String]> = .idle
        let started = phase.send(.start)
        #expect(started)
        #expect(phase.isLoading)

        let cancelled = phase.send(.cancel)   // loading(nil) + cancel → idle is valid
        #expect(cancelled)
        #expect(phase.caseName == TransitionSingleton.Constants.idleString)

        let ignored = phase.send(.cancel)     // idle + cancel is not valid
        #expect(!ignored)
    }
}
