//
//  LoadableMock.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 14/12/2026.
//

import Testing
@testable import BaseViewLoaded

extension Loadable {
    var caseName: String {
        switch self {
        case .idle: "idle"
        case .loading: "loading"
        case .loaded: "loaded"
        case .failed: "failed"
        }
    }
}
