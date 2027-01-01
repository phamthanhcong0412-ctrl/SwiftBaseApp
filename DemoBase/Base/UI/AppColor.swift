import UIKit

extension UIColor {
    /// Khởi tạo từ mã hex 0xRRGGBB. Dùng: UIColor(hex: 0x0066CC)
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }
}

/// Singleton bảng màu dùng chung (design tokens) — dùng: `AppColor.shared.primary`.
final class AppColor {

    static let shared = AppColor()
    private init() {}

    // Brand
    let primary = UIColor(hex: 0x0066CC)
    let primaryDark = UIColor(hex: 0x004C99)

    // Text
    let textPrimary = UIColor(hex: 0x1A1A1A)
    let textSecondary = UIColor(hex: 0x8A8A8E)
    let textOnPrimary = UIColor.white

    // Background / surface
    let background = UIColor(hex: 0xFFFFFF)
    let surface = UIColor(hex: 0xF2F2F7)
    let separator = UIColor(hex: 0xE5E5EA)

    // Status
    let danger = UIColor(hex: 0xE53935)
    let success = UIColor(hex: 0x2E7D32)
    let warning = UIColor(hex: 0xF9A825)
    let disabled = UIColor(hex: 0xC7C7CC)
}
