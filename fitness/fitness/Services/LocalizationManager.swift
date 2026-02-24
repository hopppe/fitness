import Foundation
import SwiftUI

@Observable
final class LocalizationManager {
    static let shared = LocalizationManager()

    private(set) var bundle: Bundle = .main
    private(set) var language: AppLanguage = .english

    private init() {}

    func setLanguage(_ language: AppLanguage) {
        self.language = language
        if let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
           let langBundle = Bundle(path: path) {
            bundle = langBundle
        } else {
            bundle = .main
        }
    }

    var locale: Locale {
        Locale(identifier: language.rawValue)
    }

    var layoutDirection: LayoutDirection {
        language.isRTL ? .rightToLeft : .leftToRight
    }
}

/// Localize a key using the current in-app language bundle.
/// Drop-in replacement for `String(localized:defaultValue:)` that respects in-app language switching.
func L(_ key: String, defaultValue: String) -> String {
    let bundle = LocalizationManager.shared.bundle
    let result = NSLocalizedString(key, bundle: bundle, comment: "")
    // NSLocalizedString returns the key itself if not found; fall back to defaultValue
    return result == key ? defaultValue : result
}
