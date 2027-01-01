import Foundation

/// Mã lỗi server. Production có 80+ mã; demo rút gọn các mã cốt lõi.
enum EResponseErrorType: Int {
    case notDefine = -1
    case success = 0
    case tokenInvalid = 4
    case tooManyFailedAttempts = 145
    case notAuthen = 401
    case notFound = 404
    case notPermission = 999

    var message: String {
        switch self {
        case .success:                return "Thành công"
        case .tokenInvalid:           return "Token không hợp lệ"
        case .tooManyFailedAttempts:  return "Quá nhiều lần thử"
        case .notAuthen:              return "Phiên đăng nhập hết hạn"
        case .notFound:               return "Không tìm thấy"
        case .notPermission:          return "Không có quyền"
        case .notDefine:              return "Lỗi không xác định"
        }
    }
}
