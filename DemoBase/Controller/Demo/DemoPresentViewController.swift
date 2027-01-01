import UIKit

/// Màn PRESENT demo — UI (status bar + nav bar close/title + nội dung) vẽ trong XIB này.
class DemoPresentViewController: BaseViewController {

    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var backButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        statusBarType = .lightContent
        backButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        statusBarView.backgroundColor = .systemGreen
        navBarView.backgroundColor = .systemGreen
        titleLabel.textColor = .white
        backButton.tintColor = .white
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    @IBAction func onClose(_ sender: UIButton) {
        dismiss(animated: true)
    }
}
