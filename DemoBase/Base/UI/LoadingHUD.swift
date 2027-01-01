import UIKit

/// Loading HUD dùng chung: nền mờ + card giữa (spinner + text tùy chọn).
final class LoadingHUD {

    static let shared = LoadingHUD()
    private init() {}

    private var overlay: UIView?

    /// Hiện loading. `message` tùy chọn (nil = chỉ spinner).
    func show(_ message: String? = nil, in host: UIView? = nil) {
        DispatchQueue.main.async {
            guard self.overlay == nil else { return }
            guard let hostView = host ?? Self.keyWindow() else { return }

            let overlay = UIView()
            overlay.backgroundColor = UIColor.black.withAlphaComponent(0.35)
            overlay.translatesAutoresizingMaskIntoConstraints = false
            hostView.addSubview(overlay)
            NSLayoutConstraint.activate([
                overlay.topAnchor.constraint(equalTo: hostView.topAnchor),
                overlay.leadingAnchor.constraint(equalTo: hostView.leadingAnchor),
                overlay.trailingAnchor.constraint(equalTo: hostView.trailingAnchor),
                overlay.bottomAnchor.constraint(equalTo: hostView.bottomAnchor)
            ])

            let card = UIView()
            card.backgroundColor = .systemBackground
            card.layer.cornerRadius = 12
            card.layer.shadowColor = UIColor.black.cgColor
            card.layer.shadowOpacity = 0.15
            card.layer.shadowRadius = 12
            card.layer.shadowOffset = CGSize(width: 0, height: 4)
            card.translatesAutoresizingMaskIntoConstraints = false
            overlay.addSubview(card)

            let spinner = UIActivityIndicatorView(style: .large)
            spinner.color = AppColor.shared.primary
            spinner.startAnimating()

            let stack = UIStackView(arrangedSubviews: [spinner])
            if let message = message, !message.isEmpty {
                let label = UILabel()
                label.text = message
                label.font = .systemFont(ofSize: 14)
                label.textColor = .secondaryLabel
                label.textAlignment = .center
                label.numberOfLines = 0
                stack.addArrangedSubview(label)
            }
            stack.axis = .vertical
            stack.spacing = 12
            stack.alignment = .center
            stack.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(stack)

            NSLayoutConstraint.activate([
                card.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
                card.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
                card.widthAnchor.constraint(greaterThanOrEqualToConstant: 100),
                card.widthAnchor.constraint(lessThanOrEqualTo: overlay.widthAnchor, multiplier: 0.7),
                stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
                stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),
                stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
                stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24)
            ])

            self.overlay = overlay
        }
    }

    func hide() {
        DispatchQueue.main.async {
            self.overlay?.removeFromSuperview()
            self.overlay = nil
        }
    }

    private static func keyWindow() -> UIView? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}
