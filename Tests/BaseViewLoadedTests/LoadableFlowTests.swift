//
//  LoadableFlowTests.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 15/12/2026.
//

import Foundation
import Testing

@testable import BaseViewLoaded

@Suite("Loadable.Flow")
struct LoadableFlowTests {
    
    private let timeIntervalStart = Date(timeIntervalSince1970: 0)
    private let timeIntervalEnd = Date(timeIntervalSince1970: 60)
    
    @Test("Buscar → resultados → falla el refresh → reintentar → éxito")
    func searchRefreshFailRetry() throws {
        var state: Loadable<[String]> = .idle
        
        state = try #require(state.reduce(.start))
        #expect(state.caseName == "loading" && state.value == nil)          // spinner a pantalla completa
        
        state = try #require(state.reduce(.succeed(["a", "b"], at: timeIntervalStart)))
        #expect(state.caseName == "loaded" && state.value == ["a", "b"])
        
        state = try #require(state.reduce(.start))
        #expect(state.caseName == "loading" && state.value == ["a", "b"])   // refresh: datos visibles
        
        state = try #require(state.reduce(.fail(TransitionSingleton.FailedError())))
        #expect(state.caseName == "failed" && state.value == ["a", "b"])    // banner + datos viejos
        
        state = try #require(state.reduce(.start))
        state = try #require(state.reduce(.succeed(["c"], at: timeIntervalEnd)))
        #expect(state.value == ["c"])
        #expect(state.current?.updatedAt == timeIntervalEnd)
    }
    
    @Test("Cancelar una recarga deja los datos como estaban")
    func cancelRefresh() throws {
        var state: Loadable<[String]> = .loaded(TransitionSingleton.Constants.oldLoaded)
        state = try #require(state.reduce(.start))
        state = try #require(state.reduce(.cancel))
        #expect(state.caseName == "loaded")
        #expect(state.current == TransitionSingleton.Constants.oldLoaded)
    }
    
    @Test("Reset desde cualquier estado vuelve a idle")
    func resetFromAnywhere() {
        let states: [Loadable<[String]>] = [
            .idle,
            .loading(previous: TransitionSingleton.Constants.oldLoaded),
            .loaded(TransitionSingleton.Constants.oldLoaded),
            .failed(TransitionSingleton.FailedError(), previous: TransitionSingleton.Constants.oldLoaded),
        ]
        for state in states {
            #expect(state.reduce(.reset)?.caseName == "idle")
        }
    }
}
