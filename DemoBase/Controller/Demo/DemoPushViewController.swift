import UIKit

/// Màn PUSH demo — kế thừa BaseNaviViewController: nav bar (status + back + title) do BASE vẽ.
class DemoPushViewController: BaseNaviViewController {

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // Programmatic — không load nib cùng tên class (tránh nib cũ sót trong bundle).
    override func loadView() {
        view = UIView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navTitle = "Push Demo"
        navBarColor = .systemBlue
        navTitleColor = .white
        statusBarType = .lightContent

        let label = UILabel()
        label.text = "Đây là màn PUSH — nav bar do BASE vẽ"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }
}
