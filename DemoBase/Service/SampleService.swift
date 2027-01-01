import Foundation

/// Service mẫu: static func + ServerRequest + HeaderService + ServerDataProvider.
/// Map JSON → Model qua ObjectMapper (Mappable).
class SampleService {

    class func getTodo(id: Int,
                       complete: @escaping (TodoSample) -> Void,
                       error: @escaping (ServerError) -> Void) {
        let url = "https://jsonplaceholder.typicode.com/todos/\(id)"
        let request = ServerRequest(url: url, httpMethod: .get, header: HeaderService().getHeader())
        ServerDataProvider.sharedInstance.execute(request, decode: TodoSample.self) { result in
            switch result {
            case .success(let todo): complete(todo)
            case .failure(let err):  error(err)
            }
        }
    }

    class func getTodos(complete: @escaping ([TodoSample]) -> Void,
                        error: @escaping (ServerError) -> Void) {
        let url = "https://jsonplaceholder.typicode.com/todos"
        let request = ServerRequest(url: url, httpMethod: .get, header: HeaderService().getHeader())
        ServerDataProvider.sharedInstance.executeArray(request, decode: TodoSample.self) { result in
            switch result {
            case .success(let list): complete(list)
            case .failure(let err):  error(err)
            }
        }
    }
}
