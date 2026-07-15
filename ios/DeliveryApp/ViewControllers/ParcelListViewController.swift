import UIKit

final class ParcelListViewController: UIViewController {

    private let user: User
    private var parcels: [Parcel] = []
    private var filteredParcels: [Parcel] = []
    private var selectedStatus: String?
    private var isLoading = false
    private var currentPage = 1

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let refreshControl = UIRefreshControl()
    private let filterControl: UISegmentedControl = {
        let statuses = ["All", "Pending", "Active", "Delivered"]
        return UISegmentedControl(items: statuses)
    }()
    private let emptyLabel: UILabel = {
        let l = UILabel()
        l.text = "No parcels found"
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
        title = user.userRole == .courier ? "My Parcels" : "Parcels"
        view.backgroundColor = Theme.surface
        setupTableView()
        setupFilterBar()
        loadParcels()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadParcels()
    }

    private func setupTableView() {
        tableView.register(ParcelCell.self)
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

    private func setupFilterBar() {
        filterControl.selectedSegmentIndex = 0
        filterControl.addTarget(self, action: #selector(filterChanged), for: .valueChanged)
        navigationItem.titleView = filterControl
    }

    @objc private func refresh() {
        currentPage = 1
        loadParcels()
    }

    @objc private func filterChanged() {
        applyFilter()
    }

    private func loadParcels() {
        guard !isLoading else { return }
        isLoading = true

        let role = user.userRole
        let courierUid = (role == .courier) ? user.uid : nil
        let customerUid = (role == .customer) ? user.uid : nil

        APIClient.shared.getParcels(
            page: currentPage,
            courierUid: courierUid,
            customerUid: customerUid
        ) { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false
            self.refreshControl.endRefreshing()

            switch result {
            case .success(let response):
                self.parcels = response.data
                self.applyFilter()
            case .failure(let error):
                self.showError(error.localizedDescription)
            }
        }
    }

    private func applyFilter() {
        switch filterControl.selectedSegmentIndex {
        case 1: filteredParcels = parcels.filter { $0.status == "pending" }
        case 2: filteredParcels = parcels.filter { ["assigned","in_transit","out_for_delivery"].contains($0.status) }
        case 3: filteredParcels = parcels.filter { $0.status == "delivered" }
        default: filteredParcels = parcels
        }
        emptyLabel.isHidden = !filteredParcels.isEmpty
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource

extension ParcelListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredParcels.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeue(ParcelCell.self, for: indexPath)
        cell.configure(with: filteredParcels[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ParcelListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let parcel = filteredParcels[indexPath.row]
        let detailVC = ParcelDetailViewController(parcel: parcel, user: user)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - ParcelCell

final class ParcelCell: UITableViewCell {

    private let trackingLabel = UILabel()
    private let statusBadge = UILabel()
    private let addressLabel = UILabel()
    private let etaLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupUI() {
        accessoryType = .disclosureIndicator

        trackingLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        trackingLabel.textColor = .label

        statusBadge.font = .systemFont(ofSize: 11, weight: .bold)
        statusBadge.textColor = .white
        statusBadge.layer.cornerRadius = 4
        statusBadge.layer.masksToBounds = true
        statusBadge.textAlignment = .center

        addressLabel.font = .systemFont(ofSize: 13)
        addressLabel.textColor = .secondaryLabel
        addressLabel.numberOfLines = 1

        etaLabel.font = .systemFont(ofSize: 12)
        etaLabel.textColor = .tertiaryLabel

        let topRow = UIStackView.horizontal(spacing: 8)
        topRow.addArrangedSubview(trackingLabel)
        topRow.addArrangedSubview(statusBadge)
        topRow.translatesAutoresizingMaskIntoConstraints = false

        let mainStack = UIStackView.vertical(spacing: 4)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.addArrangedSubview(topRow)
        mainStack.addArrangedSubview(addressLabel)
        mainStack.addArrangedSubview(etaLabel)

        contentView.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
        ])

        statusBadge.setContentHuggingPriority(.required, for: .horizontal)
    }

    func configure(with parcel: Parcel) {
        trackingLabel.text = parcel.trackingNumber
        addressLabel.text = "To: \(parcel.deliveryAddress)"
        etaLabel.text = "ETA: \(parcel.estimatedDelivery.isoDateFormatted())"

        let status = parcel.parcelStatus
        statusBadge.text = "  \(status.displayName)  "
        statusBadge.backgroundColor = Theme.statusColor(for: parcel.status)
    }
}
