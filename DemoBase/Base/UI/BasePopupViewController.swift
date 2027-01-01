import UIKit

/// Base popup full-screen: nền **tối + blur**, card giữa gồm title + content + tối đa 2 nút
/// (Huỷ / Đồng ý) với closure action riêng.
///
/// Dùng: `BasePopupViewController.show(from: self, title:..., content:..., confirmTitle:..., cancelTitle:..., onConfirm:{}, onCancel:{})`
open class BasePopupViewController: BaseViewController {

    public var popupTitle: String?
    public var popupContent: String?
    public var confirmTitle: String = "Đồng ý"
    public var cancelTitle: String? = "Huỷ"
    public var onConfirm: (() -> Void)?
    public var onCancel: (() -> Void)?

    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    public let cardView = UIView()

    @discardableResult
    public static func show(from presenter: UIViewController,
                            title: String?,
                            content: String?,
                            confirmTitle: String = "Đồng ý",
                            cancelTitle: String? = "Huỷ",
                            onConfirm: (() -> Void)? = nil,
                            onCancel: (() -> Void)? = nil) -> BasePopupViewController {
        let vc = BasePopupViewController()
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        vc.popupTitle = title
        vc.popupContent = content
        vc.confirmTitle = confirmTitle
        vc.cancelTitle = cancelTitle
        vc.onConfirm = onConfirm
        vc.onCancel = onCancel
        presenter.present(vc, animated: true)
        return vc
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupBlur()
        setupCard()
    }

    private func setupBlur() {
        blurView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(blurView)
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: view.topAnchor),
            blurView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupCard() {
        cardView.backgroundColor = .systemBackground
        cardView.layer.cornerRadius = 14
        cardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cardView)

        let titleLabel = UILabel()
        titleLabel.text = popupTitle
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.isHidden = (popupTitle?.isEmpty ?? true)

        let contentLabel = UILabel()
        contentLabel.text = popupContent
        contentLabel.font = .systemFont(ofSize: 15)
        contentLabel.textColor = .secondaryLabel
        contentLabel.textAlignment = .center
        contentLabel.numberOfLines = 0

        let cancelButton = makeButton(title: cancelTitle, primary: false, action: #selector(onCancelTapped))
        let confirmButton = makeButton(title: confirmTitle, primary: true, action: #selector(onConfirmTapped))
        let buttonsStack = UIStackView()
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 12
        buttonsStack.distribution = .fillEqually
        if let cancelButton = cancelButton { buttonsStack.addArrangedSubview(cancelButton) }
        if let confirmButton = confirmButton { buttonsStack.addArrangedSubview(confirmButton) }

        let stack = UIStackView(arrangedSubviews: [titleLabel, contentLabel, buttonsStack])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(stack)

        NSLayoutConstraint.activate([
            cardView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            cardView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.82),

            stack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20)
        ])
    }

    private func makeButton(title: String?, primary: Bool, action: Selector) -> UIButton? {
        guard let title = title, !title.isEmpty else { return nil }
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(primary ? AppColor.shared.textOnPrimary : AppColor.shared.textPrimary, for: .normal)
        button.backgroundColor = primary ? AppColor.shared.primary : AppColor.shared.surface
        button.layer.cornerRadius = 8
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc private func onConfirmTapped() {
        dismiss(animated: true) { [weak self] in self?.onConfirm?() }
    }

    @objc private func onCancelTapped() {
        dismiss(animated: true) { [weak self] in self?.onCancel?() }
    }
}
