//
//  DateFormatter+WaveCast.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import Foundation

extension Date {
    func waveCastFormatted() -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: self)
    }

    func waveCastShortDate() -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: self)
    }

    func waveCastMonthYear() -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM yyyy"
        return f.string(from: self)
    }
}
