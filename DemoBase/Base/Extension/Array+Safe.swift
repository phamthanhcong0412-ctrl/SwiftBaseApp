import Foundation

extension Array {
    /// Lấy phần tử an toàn theo index (nil nếu âm hoặc vượt quá count).
    /// Dùng: `todos.itemAtIndex(index: indexPath.row)`
    func itemAtIndex(index: Int) -> Element? {
        guard index >= 0, index < count else { return nil }
        return self[index]
    }
}
