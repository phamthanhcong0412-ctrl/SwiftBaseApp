import Foundation

/// Giữ các request đang chạy để huỷ khi VC deinit — tránh callback bắn vào VC đã mất.
class BaseDataModel {

    private var requests: [URLSessionDataTask] = []

    func track(_ task: URLSessionDataTask) {
        requests.append(task)
    }

    func removeAllRequest() {
        requests.forEach { $0.cancel() }
        requests.removeAll()
    }
}
