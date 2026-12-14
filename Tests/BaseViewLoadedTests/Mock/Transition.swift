//
//  Transition.swift
//  BaseViewLoaded
//
//  Created by PedroRamos on 14/12/2026.
//

import Testing
@testable import BaseViewLoaded

struct Transition: Sendable, CustomTestStringConvertible {
    let from: Loadable<[String]>
    let event: LoadEvent<[String]>
    
    let to: String?
    let value: [String]?
    
    init(from: Loadable<[String]>, event: LoadEvent<[String]>, to: String? = nil, value: [String]? = nil) {
        self.from = from
        self.event = event
        self.to = to
        self.value = value
    }

    var testDescription: String {
        "\(from.caseName)\(from.value == nil ? "" : "(data)") + \(event.name) → \(to ?? "not valid")"
    }
}
