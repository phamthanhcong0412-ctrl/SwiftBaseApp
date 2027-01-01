import Foundation

extension String {
    /// Lấy chuỗi đa ngôn ngữ theo key. Dùng: "Demo_Home_Reload_Button".localize
    var localize: String { NSLocalizedString(self, comment: "") }
}
