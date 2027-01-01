import Foundation

/// Cấu hình build theo môi trường. Production: đọc từ scheme/xcconfig.
enum BuildConfigEnum {
    case local, test, release

    static var current: BuildConfigEnum { .test }

    var baseUrl: String {
        switch self {
        case .local:   return "https://jsonplaceholder.typicode.com/"
        case .test:    return "https://jsonplaceholder.typicode.com/"
        case .release: return "https://api.example.com/"
        }
    }
}

/// Base URL theo từng module API. Production: mỗi case = 1 microservice.
enum APIModule {
    case common, authen, contact

    var path: String {
        switch self {
        case .common:  return "CommonAPI/"
        case .authen:  return "AuthenAPI/"
        case .contact: return "ContactAPI/"
        }
    }

    var url: String { BuildConfigEnum.current.baseUrl + path }
}
