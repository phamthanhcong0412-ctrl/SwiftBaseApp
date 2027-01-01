import Foundation

enum HTTPMethod: String {
    case get = "GET", post = "POST", put = "PUT", delete = "DELETE"
}

/// Mô tả 1 request HTTP. Production: thêm datas:[FileInfo] cho multipart upload.
struct ServerRequest {
    let requestId = UUID().uuidString
    var url: String
    var httpMethod: HTTPMethod = .get
    var parameters: [String: Any]?
    var header: [String: String]?
    var timeOut: TimeInterval = 60

    init(url: String,
         httpMethod: HTTPMethod = .get,
         parameters: [String: Any]? = nil,
         header: [String: String]? = nil,
         timeOut: TimeInterval = 60) {
        self.url = url
        self.httpMethod = httpMethod
        self.parameters = parameters
        self.header = header
        self.timeOut = timeOut
    }
}
