import UIKit

/// Base VC gọn. Toàn bộ màn dùng **nav bar tự vẽ trong XIB của màn đó**
/// → base ẩn nav bar hệ thống cho mọi màn.
open class BaseViewController: UIViewController {

    var dataModel = BaseDataModel()

    var statusBarType: UIStatusBarStyle = .default {
        didSet { setNeedsStatusBarAppearanceUpdate() }
    }
    open override var preferredStatusBarStyle: UIStatusBarStyle { statusBarType }

    /// Padding cộng thêm để nav bar không dính sát status bar (tùy chỉnh).
    private let statusBarExtraTopPadding: CGFloat = 16

    /// Chiều cao vùng status bar cho nav tự vẽ = chiều cao thật + padding.
    var statusBarHeight: CGFloat {
        let managerHeight = view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        let base = max(managerHeight, view.safeAreaInsets.top)
        let normalized = base > 0 ? base : 44   // fallback khi chưa có layout
        return normalized + statusBarExtraTopPadding
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
    }

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Mọi màn dùng nav bar tự vẽ trong XIB → ẩn nav bar hệ thống.
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    deinit {
        dataModel.removeAllRequest()
        NotificationCenter.default.removeObserver(self)
    }

    func showAlert(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
