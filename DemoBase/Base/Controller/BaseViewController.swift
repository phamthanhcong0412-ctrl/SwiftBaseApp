import UIKit

/// Base VC gọn. Toàn bộ màn dùng **nav bar tự vẽ trong XIB của màn đó**
/// → base ẩn nav bar hệ thống cho mọi màn.
open class BaseViewController: UIViewController {

    var dataModel = BaseDataModel()

    var statusBarType: UIStatusBarStyle = .default {
        didSet { setNeedsStatusBarAppearanceUpdate() }
    }
    open override var preferredStatusBarStyle: UIStatusBarStyle { statusBarType }

    /// Padding cộng thêm riêng cho iPhone Duo để nav bar không dính sát status bar.
    private let statusBarExtraTopPadding: CGFloat = 16

    /// Kiểm tra thiết bị có phải iPhone Duo (`iPhone19,4`) không (hỗ trợ cả máy thật và Simulator).
    private var isIPhoneDuo: Bool {
        #if targetEnvironment(simulator)
        let identifier = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? ""
        #else
        var systemInfo = utsname()
        uname(&systemInfo)
        let identifier = Mirror(reflecting: systemInfo.machine).children.reduce(into: "") { result, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            result.append(String(UnicodeScalar(UInt8(bitPattern: value))))
        }
        #endif
        return identifier == "iPhone19,4"
    }

    /// Chiều cao vùng status bar cho nav tự vẽ = chiều cao thật (+ 16pt chỉ trên iPhone Duo).
    var statusBarHeight: CGFloat {
        let window = view.window
        let managerHeight = window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        let windowTopInset = window?.safeAreaInsets.top ?? 0
        let base = max(managerHeight, windowTopInset)
        let normalized = base > 0 ? base : 44   // fallback khi chưa có layout
        let extraPadding: CGFloat = isIPhoneDuo ? statusBarExtraTopPadding : 0
        return normalized + extraPadding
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
