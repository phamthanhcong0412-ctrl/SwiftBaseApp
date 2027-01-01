import UIKit

/// Màn danh sách Todo — nav bar vẽ trong XIB + UITableView.
class TodoListViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!

    private var todos: [TodoSample] = []
    private let refreshControl = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Todo List"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 56
        tableView.registerCell(UITableViewCell.self)   // identifier tự = "UITableViewCell"
        refreshControl.addTarget(self, action: #selector(load), for: .valueChanged)
        tableView.refreshControl = refreshControl
        load()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    @objc private func load() {
        SampleService.getTodos(complete: { [weak self] list in
            guard let self = self else { return }
            self.todos = list
            self.tableView.reloadData()
            self.refreshControl.endRefreshing()
        }, error: { [weak self] error in
            self?.refreshControl.endRefreshing()
            self?.showToast(error.message ?? "Error")
        })
    }

    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        todos.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(UITableViewCell.self, for: indexPath)
        guard let todo = todos.itemAtIndex(index: indexPath.row) else { return cell }
        cell.textLabel?.numberOfLines = 0
        cell.textLabel?.text = todo.title
        cell.accessoryType = todo.completed ? .checkmark : .none
        return cell
    }
}
