import UIKit

/// Helper điều hướng màn hình — extension từ BaseViewController.
/// Dùng: pushVC(DemoPushViewController()) / presentVC(DemoPresentViewController())
extension BaseViewController {

    /// Push màn mới vào navigation stack.
    func pushVC(_ vc: UIViewController, animated: Bool = true) {
        navigationController?.pushViewController(vc, animated: animated)
    }

    /// Present modal (mặc định full screen). Dùng .pageSheet nếu muốn dạng sheet.
    func presentVC(_ vc: UIViewController,
                   style: UIModalPresentationStyle = .fullScreen,
                   animated: Bool = true) {
        vc.modalPresentationStyle = style
        present(vc, animated: animated)
    }

    func popVC(animated: Bool = true) {
        navigationController?.popViewController(animated: animated)
    }

    func popToRoot(animated: Bool = true) {
        navigationController?.popToRootViewController(animated: animated)
    }
}
