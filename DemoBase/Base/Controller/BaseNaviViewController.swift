import UIKit

/// Base có sẵn **nav bar tự vẽ** (status bar + back + tiêu đề) để màn con chỉ set title/màu.
/// Kế thừa: `class X: BaseNaviViewController { override func viewDidLoad() { super...; navTitle = "X" } }`
open class BaseNaviViewController: BaseViewController {

    let statusBarView = UIView()
    let navBarView = UIView()
    let backButton = UIButton(type: .system)
    let titleLabel = UILabel()

    private var statusBarHeightConstraint: NSLayoutConstraint?
    private let navBarHeight: CGFloat = 44

    /// Tiêu đề nav bar.
    var navTitle: String? { didSet { titleLabel.text = navTitle } }
    /// Màu nền cả dải status bar + nav bar.
    var navBarColor: UIColor = .systemBackground { didSet { applyColors() } }
    /// Màu chữ title + nút back.
    var navTitleColor: UIColor = .label { didSet { applyColors() } }
    /// Ẩn nút back (màn gốc cũng tự ẩn).
    var hidesBackButton: Bool = false { didSet { backButton.isHidden = hidesBackButton } }

    open override func viewDidLoad() {
        super.viewDidLoad()
        setupStatusBar()
        setupNavBar()
        additionalSafeAreaInsets.top = navBarHeight
    }

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let isRoot = navigationController?.viewControllers.first === self
        backButton.isHidden = hidesBackButton || (isRoot && presentingViewController == nil)
        if titleLabel.text == nil { titleLabel.text = navTitle }
    }

    open override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint?.constant = statusBarHeight
    }

    /// Mốc để màn con gắn content ngay dưới nav bar (không bị nav che).
    public var contentTopAnchor: NSLayoutYAxisAnchor { navBarView.bottomAnchor }

    private func setupStatusBar() {
        statusBarView.translatesAutoresizingMaskIntoConstraints = false
        statusBarView.backgroundColor = navBarColor
        view.addSubview(statusBarView)
        let h = statusBarView.heightAnchor.constraint(equalToConstant: statusBarHeight)
        NSLayoutConstraint.activate([
            statusBarView.topAnchor.constraint(equalTo: view.topAnchor),
            statusBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            statusBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            h
        ])
        statusBarHeightConstraint = h
    }

    private func setupNavBar() {
        navBarView.translatesAutoresizingMaskIntoConstraints = false
        navBarView.backgroundColor = navBarColor
        view.addSubview(navBarView)

        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = navTitleColor
        backButton.addTarget(self, action: #selector(onBackTapped), for: .touchUpInside)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = navTitleColor
        titleLabel.textAlignment = .center
        titleLabel.text = navTitle

        navBarView.addSubview(backButton)
        navBarView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            navBarView.topAnchor.constraint(equalTo: statusBarView.bottomAnchor),
            navBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navBarView.heightAnchor.constraint(equalToConstant: navBarHeight),

            backButton.leadingAnchor.constraint(equalTo: navBarView.leadingAnchor, constant: 8),
            backButton.centerYAnchor.constraint(equalTo: navBarView.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 36),
            backButton.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.centerXAnchor.constraint(equalTo: navBarView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: navBarView.centerYAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: backButton.trailingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: navBarView.trailingAnchor, constant: -44)
        ])
    }

    private func applyColors() {
        statusBarView.backgroundColor = navBarColor
        navBarView.backgroundColor = navBarColor
        titleLabel.textColor = navTitleColor
        backButton.tintColor = navTitleColor
    }

    @objc private func onBackTapped() { didTapBack() }

    /// Override nếu muốn xử lý back khác. Mặc định: pop hoặc dismiss.
    open func didTapBack() {
        if let nav = navigationController, nav.viewControllers.count > 1 {
            nav.popViewController(animated: true)
        } else if presentingViewController != nil {
            dismiss(animated: true)
        }
    }
}
