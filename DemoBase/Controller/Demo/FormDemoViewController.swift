import UIKit

/// Form demo: ảnh (Kingfisher) + 2 text field (toolbar Prev/Next/Done) + validate.
class FormDemoViewController: BaseFormViewController {

    private let imageView = UIImageView()
    private let nameField = UITextField()
    private let emailField = UITextField()

    init() { super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    override func loadView() { view = UIView() }

    override func viewDidLoad() {
        super.viewDidLoad()
        navTitle = "Form Demo"

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .secondarySystemBackground
        imageView.heightAnchor.constraint(equalToConstant: 120).isActive = true
        imageView.setImage(url: "https://picsum.photos/600/240",
                           placeholder: UIImage(systemName: "photo"))

        styleField(nameField, placeholder: "Họ tên")
        styleField(emailField, placeholder: "Email")
        setupKeyboardToolbar(for: [nameField, emailField])

        let validateButton = UIButton(type: .system)
        validateButton.setTitle("Kiểm tra", for: .normal)
        validateButton.backgroundColor = .secondarySystemBackground
        validateButton.layer.cornerRadius = 8
        validateButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        validateButton.addTarget(self, action: #selector(onValidate), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [imageView, nameField, emailField, validateButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentTopAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func styleField(_ field: UITextField, placeholder: String) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.heightAnchor.constraint(equalToConstant: 44).isActive = true
    }

    @objc private func onValidate() {
        if let empty = firstEmptyField(among: [nameField, emailField]) {
            Toast.show("Vui lòng nhập đủ thông tin")
            empty.becomeFirstResponder()
            return
        }
        BaseDialog.show(title: "OK", message: "Form hợp lệ: \(nameField.text ?? "")")
    }
}
