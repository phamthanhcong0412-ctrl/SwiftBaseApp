import UIKit

/// Màn Home — UI (status bar + nav bar + nút + kết quả) vẽ trong XIB.
class DemoHomeViewController: BaseViewController {

    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var reloadButton: UIButton!
    @IBOutlet private weak var pushButton: UIButton!
    @IBOutlet private weak var presentButton: UIButton!
    @IBOutlet private weak var resultLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Demo Base"
        reloadButton.setTitle("Demo_Home_Reload_Button".localize, for: .normal)
        pushButton.setTitle("Demo_Home_Push_Button".localize, for: .normal)
        presentButton.setTitle("Demo_Home_Present_Button".localize, for: .normal)
        reloadButton.addTarget(self, action: #selector(loadSample), for: .touchUpInside)
        pushButton.addTarget(self, action: #selector(onPushXib), for: .touchUpInside)
        presentButton.addTarget(self, action: #selector(onPresentXib), for: .touchUpInside)
        resultLabel.numberOfLines = 0
        resultLabel.text = "Demo_Home_Loading".localize

        NotificationCenter.default.addObserver(self, selector: #selector(onUnauthorized),
                                               name: .didReceiveUnauthorized, object: nil)
        loadSample()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    @objc private func loadSample() {
        resultLabel.text = "Demo_Home_Loading".localize
        showLoading("Demo_Home_Loading".localize)
        SampleService.getTodo(id: 1, complete: { [weak self] todo in
            self?.hideLoading()
            self?.resultLabel.text = "✅ \(todo.title)\ncompleted: \(todo.completed)"
        }, error: { [weak self] error in
            self?.hideLoading()
            self?.resultLabel.text = "❌ \(error.message ?? "Error")"
            self?.showToast(error.message ?? "Error")
        })
    }

    @objc private func onPushXib() {
        pushVC(DemoPushViewController())
    }

    @objc private func onPresentXib() {
        presentVC(DemoPresentViewController(nibName: "DemoPresentViewController", bundle: nil))
    }

    @objc private func onUnauthorized() {
        showAlert("Phiên đăng nhập hết hạn, vui lòng đăng nhập lại")
    }
}
