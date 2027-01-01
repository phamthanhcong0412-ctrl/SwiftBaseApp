import UIKit

/// Vị trí hiện toast.
enum ToastPosition { case top, bottom }

/// Toast dùng chung — hiện message ngắn ở đáy/đỉnh màn hình (tự ẩn).
enum Toast {

    static func show(_ message: String,
                     position: ToastPosition = .bottom,
                     duration: TimeInterval = 2) {
        guard let host = keyWindow() else { return }

        let container = UIView()
        container.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        container.layer.cornerRadius = 8
        container.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = message
        label.textColor = .white
        label.font = .systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(label)
        host.addSubview(container)

        let vertical: NSLayoutConstraint
        switch position {
        case .bottom:
            vertical = container.bottomAnchor.constraint(equalTo: host.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        case .top:
            vertical = container.topAnchor.constraint(equalTo: host.safeAreaLayoutGuide.topAnchor, constant: 40)
        }

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            container.centerXAnchor.constraint(equalTo: host.centerXAnchor),
            container.leadingAnchor.constraint(greaterThanOrEqualTo: host.leadingAnchor, constant: 24),
            container.trailingAnchor.constraint(lessThanOrEqualTo: host.trailingAnchor, constant: -24),
            vertical
        ])
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            container.removeFromSuperview()
        }
    }

    private static func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}
