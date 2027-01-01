import Foundation

/// Singleton quản lý session + user hiện tại.
class AppUser: NSObject {

    static let shared = AppUser()

    var sesstionID: String? {
        get { CacheUtils.shared.string(forKey: "sessionId") }
        set { CacheUtils.shared.set(newValue, forKey: "sessionId") }
    }

    var userName: String? {
        get { CacheUtils.shared.string(forKey: "userName") }
        set { CacheUtils.shared.set(newValue, forKey: "userName") }
    }

    func logout() {
        sesstionID = nil
        userName = nil
    }
}
