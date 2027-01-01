import Foundation
import ObjectMapper

/// Chuẩn response backend: `{ Success, Code, Message, Data }` — ObjectMapper.
class BaseServiceOutput<T: Mappable>: Mappable {
    var success: Bool = false
    var code: Int = 0
    var message: String?
    var data: T?

    required init?(map: Map) {}

    func mapping(map: Map) {
        success <- map["success"]
        code    <- map["code"]
        message <- map["message"]
        data    <- map["data"]
    }
}
