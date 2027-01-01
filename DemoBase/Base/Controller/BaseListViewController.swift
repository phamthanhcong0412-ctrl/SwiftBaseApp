import UIKit

/// Base cho màn hình danh sách: table view + pull-to-refresh + hook cho subclass.
/// Production: thêm load-more (pagination), shimmer placeholder, empty state.
open class BaseListViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {

    let tableView = UITableView(frame: .zero, style: .plain)
    private let refreshControl = UIRefreshControl()

    /// Số item hiện có — subclass override.
    open var numberOfItems: Int { 0 }

    /// Đăng ký cell — subclass override.
    open func registerCells() {}

    /// Tạo cell — subclass override.
    open func cell(for tableView: UITableView, at indexPath: IndexPath) -> UITableViewCell {
        UITableViewCell()
    }

    /// Chọn dòng — subclass override nếu cần.
    open func didSelectRow(at indexPath: IndexPath) {}

    /// Gọi khi kéo refresh — subclass override để load lại.
    open func onRefresh() { endRefresh() }

    open override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        registerCells()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 56
        tableView.tableFooterView = UIView()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func handleRefresh() { onRefresh() }

    func endRefresh() {
        if refreshControl.isRefreshing { refreshControl.endRefreshing() }
    }

    // MARK: - UITableViewDataSource
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        numberOfItems
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        cell(for: tableView, at: indexPath)
    }

    // MARK: - UITableViewDelegate
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        didSelectRow(at: indexPath)
    }
}
