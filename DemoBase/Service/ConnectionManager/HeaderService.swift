import Foundation

/// Build HTTP headers chuẩn cho mọi request (trừ login).
class HeaderService {

    func getHeader() -> [String: String] {
        var header = HeaderService.buildDictHeader()
        TokenAuthHandler().apply(to: &header)
        return header
    }

    /// Dùng cho API login (không gắn session).
    func getHeaderNoSessionid() -> [String: String] {
        var header = HeaderService.buildDictHeader()
        header.removeValue(forKey: "x-sessionid")
        return header
    }

    static func buildDictHeader() -> [String: String] {
        var result: [String: String] = [:]
        result["AppVersion"] = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        result["DeviceOS"] = "IOS"
        result["Content-Type"] = "application/json; charset=utf-8"
        result["x-culture"] = CacheUtils.shared.language
        return result
    }
}
