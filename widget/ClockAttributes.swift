//
//  ClockAttributes.swift
//  myTimer
//
//  Created by jhchoo on 12/9/26.
//

import ActivityKit
import Foundation

struct ClockAttributes: nonisolated ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var start: Date
    }
}
