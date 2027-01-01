import UIKit

/// Màn demo: UICollectionView (grid) + nút Toast / Dialog / Popup.
class UIDemoViewController: BaseNaviViewController {

    private let numbers = Array(1...30)

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.dataSource = self
        cv.delegate = self
        cv.registerCell(UIDemoCell.self)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    init() { super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    override func loadView() { view = UIView() }

    override func viewDidLoad() {
        super.viewDidLoad()
        navTitle = "UI Demo"

        let toastBtn = makeButton("Toast", action: #selector(onToast))
        let dialogBtn = makeButton("Dialog", action: #selector(onDialog))
        let popupBtn = makeButton("Popup", action: #selector(onPopup))
        let cacheBtn = makeButton("Clear cache", action: #selector(onClearCache))
        let stack = UIStackView(arrangedSubviews: [toastBtn, dialogBtn, popupBtn, cacheBtn])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(collectionView)
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: contentTopAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: stack.topAnchor, constant: -16),

            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    private func makeButton(_ title: String, action: Selector) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.backgroundColor = .secondarySystemBackground
        b.layer.cornerRadius = 8
        b.heightAnchor.constraint(equalToConstant: 44).isActive = true
        b.addTarget(self, action: action, for: .touchUpInside)
        return b
    }

    @objc private func onToast() {
        Toast.show("Toast ở ĐỈNH (top)", position: .top)
        Toast.show("Toast ở ĐÁY (bottom)", position: .bottom)
    }

    @objc private func onClearCache() {
        CacheManager.shared.clearCache { Toast.show("Đã xoá cache") }
    }

    @objc private func onDialog() {
        BaseDialog.show(title: "Dialog demo", message: "Đây là BaseDialog dùng chung",
                        confirmTitle: "Đồng ý", cancelTitle: "Huỷ",
                        onConfirm: { Toast.show("Đã Đồng ý") })
    }

    @objc private func onPopup() {
        BasePopupViewController.show(
            from: self,
            title: "Popup demo",
            content: "BasePopupViewController: nền blur + title + content + 2 nút.",
            confirmTitle: "Đồng ý",
            cancelTitle: "Huỷ",
            onConfirm: { Toast.show("Đã Đồng ý") },
            onCancel: { Toast.show("Đã Huỷ") }
        )
    }
}

extension UIDemoViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        numbers.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(UIDemoCell.self, for: indexPath)
        if let n = numbers.itemAtIndex(index: indexPath.item) {
            cell.setNumber(n)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let columns: CGFloat = 4
        let spacing: CGFloat = 8
        let total = collectionView.bounds.width
        let width = (total - spacing * (columns - 1)) / columns
        return CGSize(width: floor(width), height: width)
    }
}

/// Cell grid demo.
final class UIDemoCell: UICollectionViewCell {
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .secondarySystemBackground
        contentView.layer.cornerRadius = 8
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16, weight: .medium)
        contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { super.init(coder: coder) }

    func setNumber(_ n: Int) { label.text = "\(n)" }
}
