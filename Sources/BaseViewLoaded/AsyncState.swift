//
//  AsyncState.swift
//  BaseViewLoadedFramework
//
//  Created by PedroRamos on 14/12/2026.
//

import Foundation
import Observation

@MainActor @Observable
public final class AsyncState<Value: Sendable> {
    public private(set) var phase: Loadable<Value>

    @ObservationIgnored private var generation = 0
    @ObservationIgnored private let now: @Sendable () -> Date

    public init(initial: Loadable<Value> = .idle,
                now: @escaping @Sendable () -> Date = { .now }) {
        self.phase = initial
        self.now = now
    }

    public func load(_ operation: () async throws -> Value) async {
        generation &+= 1
        let id = generation
        send(.start)

        let event: LoadEvent<Value>
        do {
            let value = try await operation()
            event = .finish(.success(value), at: now())
        } catch {
            event = Task.isCancelled ? .cancel : .finish(.failure(error), at: now())
        }

        guard id == generation else { return }
        send(event)
    }

    public func reset() {
        generation &+= 1
        send(.reset)
    }

    private func send(_ event: LoadEvent<Value>) {
        if let next = phase.reduce(event) { phase = next }
    }
}
