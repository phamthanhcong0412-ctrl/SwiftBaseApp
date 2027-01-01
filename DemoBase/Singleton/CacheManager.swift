import UIKit
import Kingfisher

/// Singleton quản lý cache: tính dung lượng + xoá cache (ảnh, HTTP, file tạm).
final class CacheManager {

    static let shared = CacheManager()
    private init() {}

    /// Xoá toàn bộ cache: ảnh Kingfisher + URLCache + file thư mục tạm.
    /// KHÔNG đụng UserDefaults/session (đăng nhập giữ nguyên).
    func clearCache(completion: (() -> Void)? = nil) {
        ImageCache.default.clearMemoryCache()
        ImageCache.default.clearDiskCache()
        URLCache.shared.removeAllCachedResponses()

        let tmp = FileManager.default.temporaryDirectory
        if let items = try? FileManager.default.contentsOfDirectory(at: tmp, includingPropertiesForKeys: nil) {
            items.forEach { try? FileManager.default.removeItem(at: $0) }
        }
        completion?()
    }
}
