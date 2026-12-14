//
//  AsyncStateTests.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 15/12/2026.
//

import Foundation
import Testing

@testable import BaseViewLoaded

@Suite("AsyncState")
@MainActor
struct AsyncStateTests {
    
    private let timeIntervalStart = Date(timeIntervalSince1970: 0)
    private let timeIntervalEnd = Date(timeIntervalSince1970: 60)

    @Test("load exitoso dispara start → succeed")
    func successfulLoad() async {
        let state = AsyncState<[String]>(now: { timeIntervalEnd })
        await state.load { ["ok"] }
        #expect(state.phase.caseName == "loaded")
        #expect(state.phase.current?.updatedAt == timeIntervalEnd)
    }

    @Test("load con error dispara start → fail")
    func failingLoad() async {
        let state = AsyncState<[String]>(initial: .loaded(TransitionSingleton.Constants.oldLoaded))
        await state.load { throw TransitionSingleton.FailedError() }
        #expect(state.phase.caseName == "failed")
        #expect(state.phase.value == ["old"])
    }

    @Test("Cancelar la tarea dispara .cancel y restaura los datos")
    func cancellation() async {
        let state = AsyncState<[String]>(initial: .loaded(TransitionSingleton.Constants.oldLoaded))
        let task = Task {
            await state.load {
                try await Task.sleep(for: .seconds(10))
                return ["new"]
            }
        }
        task.cancel()
        await task.value
        #expect(state.phase.caseName == "loaded")
        #expect(state.phase.value == ["old"])
    }

    @Test("Si hay dos cargas, gana la última aunque la primera termine después")
    func lastLoadWins() async {
        let state = AsyncState<[String]>()
        let slow = Task {
            await state.load {
                try await Task.sleep(for: .milliseconds(300))
                return ["old"]
            }
        }
        while !state.phase.isLoading { await Task.yield() }

        await state.load { ["new"] }
        await slow.value

        #expect(state.phase.value == ["new"])
    }

    @Test("reset invalida una carga en curso")
    func resetDuringLoad() async {
        let state = AsyncState<[String]>()
        let slow = Task {
            await state.load {
                try await Task.sleep(for: .milliseconds(200))
                return ["tarde"]
            }
        }
        while !state.phase.isLoading { await Task.yield() }

        state.reset()
        await slow.value

        #expect(state.phase.caseName == "idle")
    }
}
