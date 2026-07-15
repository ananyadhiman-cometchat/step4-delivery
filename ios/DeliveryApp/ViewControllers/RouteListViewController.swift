import UIKit

final class RouteListViewController: UIViewController {

    private let user: User
    private var routes: [Route] = []

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let refreshControl = UIRefreshControl()
    private let emptyLabel: UILabel = {
        let l = UILabel()
        l.text = "No routes found"
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.font = .systemFont(ofSize: 16)
        l.isHidden = true
        return l
    }()

    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Routes"
        view.backgroundColor = Theme.surface
        setupTableView()
        loadRoutes()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadRoutes()
    }

    private func setupTableView() {
        tableView.register(RouteCell.self)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refresh), for: .valueChanged)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    @objc private func refresh() {
        loadRoutes()
    }

    private func loadRoutes() {
        let courierFilter: String? = user.userRole == .courier ? user.uid : nil
        APIClient.shared.getRoutes(courierUid: courierFilter) { [weak self] result in
            guard let self = self else { return }
            self.refreshControl.endRefreshing()
            switch result {
            case .success(let response):
                self.routes = response.data
                self.emptyLabel.isHidden = !self.routes.isEmpty
                self.tableView.reloadData()
            case .failure(let error):
                self.showError(error.localizedDescription)
            }
        }
    }
}

// MARK: - UITableViewDataSource

extension RouteListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        routes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeue(RouteCell.self, for: indexPath)
        cell.configure(with: routes[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension RouteListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - RouteCell

final class RouteCell: UITableViewCell {

    private let dateLabel = UILabel()
    private let statusBadge = UILabel()
    private let parcelsLabel = UILabel()
    private let courierLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupUI() {
        dateLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        dateLabel.textColor = .label

        statusBadge.font = .systemFont(ofSize: 11, weight: .bold)
        statusBadge.textColor = .white
        statusBadge.layer.cornerRadius = 4
        statusBadge.layer.masksToBounds = true
        statusBadge.textAlignment = .center

        parcelsLabel.font = .systemFont(ofSize: 13)
        parcelsLabel.textColor = .secondaryLabel

        courierLabel.font = .systemFont(ofSize: 12)
        courierLabel.textColor = .tertiaryLabel

        let topRow = UIStackView.horizontal(spacing: 8)
        topRow.addArrangedSubview(dateLabel)
        topRow.addArrangedSubview(statusBadge)
        statusBadge.setContentHuggingPriority(.required, for: .horizontal)

        let mainStack = UIStackView.vertical(spacing: 4)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.addArrangedSubview(topRow)
        mainStack.addArrangedSubview(parcelsLabel)
        mainStack.addArrangedSubview(courierLabel)

        contentView.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
        ])
    }

    func configure(with route: Route) {
        dateLabel.text = route.date
        parcelsLabel.text = "\(route.parcelIds.count) parcel(s)"
        courierLabel.text = "Courier: \(route.courierUid)"

        let statusColor: UIColor
        switch route.status {
        case "active": statusColor = Theme.success
        case "completed": statusColor = .systemGray
        default: statusColor = Theme.warning
        }
        statusBadge.text = "  \(route.status.capitalized)  "
        statusBadge.backgroundColor = statusColor
    }
}
