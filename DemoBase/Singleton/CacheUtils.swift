import Foundation

/// Wrapper UserDefaults. Production: 2 tầng (memory + disk), chia sẻ Widget qua App Group.
class CacheUtils {

    static let shared = CacheUtils()
    private let defaults = UserDefaults.standard
    private let languageKey = "language"

    var language: String { defaults.string(forKey: languageKey) ?? "vi" }

    func setLanguage(_ code: String) { defaults.set(code, forKey: languageKey) }

    func set(_ value: Any?, forKey key: String) { defaults.set(value, forKey: key) }

    func string(forKey key: String) -> String? { defaults.string(forKey: key) }

    /// Xoá toàn bộ UserDefaults của app (reset sạch — dùng khi logout/đổi tài khoản).
    func clearAll() {
        if let domain = Bundle.main.bundleIdentifier {
            defaults.removePersistentDomain(forName: domain)
        }
    }
}
