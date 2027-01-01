import Foundation

/// Lỗi chuẩn của tầng networking. UI chỉ cần đọc message/errorCode.
struct ServerError: Error {
    var message: String?
    var errorCode: EResponseErrorType = .notDefine
    var subCode: Int?

    init(message: String? = nil,
         errorCode: EResponseErrorType = .notDefine,
         subCode: Int? = nil) {
        self.message = message
        self.errorCode = errorCode
        self.subCode = subCode
    }
}
