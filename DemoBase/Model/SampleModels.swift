import Foundation
import ObjectMapper

/// Model mẫu cho API demo (jsonplaceholder /todos). ObjectMapper `Mappable`.
class TodoSample: BaseEntity {
    var userId: Int = 0
    var id: Int = 0
    var title: String = ""
    var completed: Bool = false

    required init?(map: Map) {}

    init(userId: Int, id: Int, title: String, completed: Bool) {
        self.userId = userId
        self.id = id
        self.title = title
        self.completed = completed
    }

    func mapping(map: Map) {
        userId    <- map["userId"]
        id        <- map["id"]
        title     <- map["title"]
        completed <- map["completed"]
    }
}
