//
//  LoadEventMock.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 14/12/2026.
//

import Testing
@testable import BaseViewLoaded

extension LoadEvent {
    var name: String {
        switch self {
        case .start: "start"
        case .finish: "finish"
        case .cancel: "cancel"
        case .reset: "reset"
        }
    }
}
