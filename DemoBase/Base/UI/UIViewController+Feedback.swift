import UIKit

/// UI feedback dùng chung: loading HUD, toast, alert confirm.
extension UIViewController {

    // MARK: - Loading (HUD card giữa màn)
    func showLoading(_ message: String? = nil) {
        LoadingHUD.shared.show(message, in: view)
    }

    func hideLoading() {
        LoadingHUD.shared.hide()
    }

    // MARK: - Toast
    func showToast(_ message: String, duration: TimeInterval = 2) {
        Toast.show(message, duration: duration)
    }

    // MARK: - Alert confirm
    func showConfirm(title: String? = nil,
                     message: String?,
                     confirmTitle: String = "OK",
                     cancelTitle: String = "Huỷ",
                     onConfirm: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel))
        alert.addAction(UIAlertAction(title: confirmTitle, style: .default) { _ in onConfirm() })
        present(alert, animated: true)
    }
}
