import Foundation

class Utils {

    /// Production: gọi API refresh token rồi retry request gốc.
    /// Demo: stub — chỉ báo hoàn tất.
    static func handleRelogin(completion: @escaping () -> Void) {
        completion()
    }
}

extension Notification.Name {
    /// Post khi server trả 401 → nơi observe điều hướng về màn đăng nhập.
    static let didReceiveUnauthorized = Notification.Name("didReceiveUnauthorized")
}
