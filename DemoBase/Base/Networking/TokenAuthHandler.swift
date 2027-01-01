import Foundation

/// Tương đương JWTAuthHandler.adapt() bên production: chèn session vào header.
/// Móc refresh token 401 được xử lý ở ServerDataProvider (production: interceptor Alamofire).
struct TokenAuthHandler {

    func apply(to header: inout [String: String]) {
        if let sessionID = AppUser.shared.sesstionID {
            header["x-sessionid"] = sessionID
        }
    }
}
