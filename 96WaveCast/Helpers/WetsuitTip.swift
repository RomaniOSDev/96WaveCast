//
//  WetsuitTip.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import Foundation

enum WetsuitTip {
    static func recommendation(for waterTempCelsius: Int) -> String {
        switch waterTempCelsius {
        case ...14: return "5/4 mm or drysuit"
        case 15...18: return "4/3 mm"
        case 19...21: return "3/2 mm"
        case 22...24: return "2 mm springsuit or rashguard"
        case 25...: return "Rashguard or boardshorts"
        default: return "—"
        }
    }
}
