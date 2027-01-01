import Foundation
import ObjectMapper

/// Singleton thực thi HTTP. Production: thay URLSession bằng Alamofire Session +
/// JWTAuthHandler interceptor. JSON ↔ Model qua ObjectMapper.
class ServerDataProvider {

    static let sharedInstance = ServerDataProvider()

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        session = URLSession(configuration: config)
    }

    /// Map JSON → T (1 object) qua ObjectMapper.
    func execute<T: Mappable>(_ request: ServerRequest,
                              decode: T.Type,
                              completion: @escaping (Result<T, ServerError>) -> Void) {
        perform(request) { result in
            switch result {
            case .failure(let err): completion(.failure(err))
            case .success(let json):
                if let obj = Mapper<T>().map(JSONObject: json) {
                    completion(.success(obj))
                } else {
                    completion(.failure(ServerError(message: "Parse lỗi (ObjectMapper)")))
                }
            }
        }
    }

    /// Map JSON array → [T] qua ObjectMapper.
    func executeArray<T: Mappable>(_ request: ServerRequest,
                                   decode: T.Type,
                                   completion: @escaping (Result<[T], ServerError>) -> Void) {
        perform(request) { result in
            switch result {
            case .failure(let err): completion(.failure(err))
            case .success(let json):
                if let arr = Mapper<T>().mapArray(JSONObject: json) {
                    completion(.success(arr))
                } else {
                    completion(.failure(ServerError(message: "Parse lỗi (ObjectMapper)")))
                }
            }
        }
    }

    /// Request thô → JSON (Any).
    private func perform(_ request: ServerRequest,
                         completion: @escaping (Result<Any, ServerError>) -> Void) {
        guard let url = URL(string: request.url) else {
            completion(.failure(ServerError(message: "URL không hợp lệ")))
            return
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.httpMethod.rawValue
        urlRequest.timeoutInterval = request.timeOut
        request.header?.forEach { urlRequest.setValue($1, forHTTPHeaderField: $0) }
        if let params = request.parameters, request.httpMethod != .get {
            urlRequest.httpBody = try? JSONSerialization.data(withJSONObject: params)
        }

        session.dataTask(with: urlRequest) { data, response, error in
            DispatchQueue.main.async {
                if let http = response as? HTTPURLResponse, http.statusCode == 401 {
                    // 401: auto-logout + phát thông báo để điều hướng về login.
                    AppUser.shared.logout()
                    NotificationCenter.default.post(name: .didReceiveUnauthorized, object: nil)
                    completion(.failure(ServerError(message: "Phiên hết hạn (401)", errorCode: .notAuthen)))
                    return
                }
                guard let data = data, error == nil else {
                    completion(.failure(ServerError(message: error?.localizedDescription ?? "Lỗi mạng")))
                    return
                }
                do {
                    let json = try JSONSerialization.jsonObject(with: data)
                    completion(.success(json))
                } catch {
                    completion(.failure(ServerError(message: "Parse lỗi: \(error.localizedDescription)")))
                }
            }
        }.resume()
    }
}
