//
//  AppActions.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import UIKit
import StoreKit

enum AppActions {
    static func openPrivacyPolicy() {
        if let url = URL(string: AppLinks.privacyPolicy) {
            UIApplication.shared.open(url)
        }
    }

    static func openTerms() {
        if let url = URL(string: AppLinks.termsOfUse) {
            UIApplication.shared.open(url)
        }
    }

    static func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
