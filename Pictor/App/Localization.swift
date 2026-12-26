import Foundation

/// The languages the interface can be shown in.
enum AppLanguage: String, CaseIterable {
    case chinese = "zh-Hans"
    case english = "en"

    /// Shown in the language menu in the language's own script.
    var nativeName: String {
        switch self {
        case .chinese: return "简体中文"
        case .english: return "English"
        }
    }
}

/// Tiny in-app localisation table. The interface defaults to Chinese and can
/// be switched to English from the app menu; the choice is persisted in
/// UserDefaults and broadcast so open windows and the menu bar can refresh.
enum L10n {
    static let languageDidChange = Notification.Name("AppLanguageDidChange")

    private static let defaultsKey = "appLanguage"

    /// Chinese unless the user has picked another language.
    static var language: AppLanguage {
        get {
            guard let raw = UserDefaults.standard.string(forKey: defaultsKey),
                  let language = AppLanguage(rawValue: raw) else { return .chinese }
            return language
        }
        set {
            let old = language
            UserDefaults.standard.set(newValue.rawValue, forKey: defaultsKey)
            // AppKit's own panels read this on launch, so the next launch's
            // print/open/save dialogs match the chosen language too.
            UserDefaults.standard.set([newValue.rawValue], forKey: "AppleLanguages")
            if old != newValue {
                NotificationCenter.default.post(name: languageDidChange, object: nil)
            }
        }
    }

    static var isChinese: Bool { language == .chinese }

    /// Pick the Chinese or English text for the current language.
    static func t(_ english: String, _ chinese: String) -> String {
        isChinese ? chinese : english
    }
}
