import UIKit

final class DashboardViewController: UIViewController {

    private let user: User
    private var parcels: [Parcel] = []
    private var routes: [Route] = []

    private let scrollView = UIScrollView()
    private let stackView = UIStackView.vertical(spacing: 16)
    private let loadingIndicator = UIActivityIndicatorView(style: .large)

    // Stat cards
    private let greetingLabel = UILabel()
    private let roleLabel = UILabel()
    private let statsStack = UIStackView.horizontal(spacing: 12)

    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Dashboard"
        view.backgroundColor = Theme.surface
        setupLayout()
        loadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.pinToSafeArea(of: view)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32),
        ])

        greetingLabel.font = .systemFont(ofSize: 22, weight: .bold)
        greetingLabel.textColor = .label
        greetingLabel.text = "Welcome, \(user.name)"

        roleLabel.font = .systemFont(ofSize: 14)
        roleLabel.textColor = .secondaryLabel
        roleLabel.text = "Role: \(user.role.capitalized)"

        let headerStack = UIStackView.vertical(spacing: 4)
        headerStack.addArrangedSubview(greetingLabel)
        headerStack.addArrangedSubview(roleLabel)

        statsStack.distribution = .fillEqually
        statsStack.alignment = .fill

        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false

        stackView.addArrangedSubview(headerStack)
        stackView.addArrangedSubview(statsStack)
        stackView.addArrangedSubview(loadingIndicator)
    }

    private func loadData() {
        loadingIndicator.startAnimating()
        let role = user.userRole

        switch role {
        case .customer:
            APIClient.shared.getParcels(customerUid: user.uid) { [weak self] result in
                self?.loadingIndicator.stopAnimating()
                if case .success(let response) = result {
                    self?.parcels = response.data
                    self?.updateStats()
                }
            }
        case .courier:
            APIClient.shared.getParcels(courierUid: user.uid) { [weak self] result in
                self?.loadingIndicator.stopAnimating()
                if case .success(let response) = result {
                    self?.parcels = response.data
                    self?.updateStats()
                }
            }
        case .admin, .dispatcher:
            APIClient.shared.getParcels { [weak self] result in
                guard let self = self else { return }
                if case .success(let response) = result {
                    self.parcels = response.data
                }
                APIClient.shared.getRoutes { routeResult in
                    self.loadingIndicator.stopAnimating()
                    if case .success(let routeResponse) = routeResult {
                        self.routes = routeResponse.data
                    }
                    self.updateStats()
                }
            }
        default:
            loadingIndicator.stopAnimating()
        }
    }

    private func updateStats() {
        statsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let role = user.userRole

        switch role {
        case .customer:
            let total = parcels.count
            let delivered = parcels.filter { $0.status == "delivered" }.count
            let inTransit = parcels.filter { $0.status == "in_transit" || $0.status == "out_for_delivery" }.count
            addStatCard(value: "\(total)", label: "Total Parcels", color: Theme.primary)
            addStatCard(value: "\(inTransit)", label: "In Transit", color: Theme.warning)
            addStatCard(value: "\(delivered)", label: "Delivered", color: Theme.success)

        case .courier:
            let assigned = parcels.filter { $0.status == "assigned" }.count
            let outForDelivery = parcels.filter { $0.status == "out_for_delivery" }.count
            let delivered = parcels.filter { $0.status == "delivered" }.count
            addStatCard(value: "\(assigned)", label: "Assigned", color: Theme.primary)
            addStatCard(value: "\(outForDelivery)", label: "Out for Delivery", color: Theme.warning)
            addStatCard(value: "\(delivered)", label: "Delivered", color: Theme.success)

        case .admin, .dispatcher:
            let pending = parcels.filter { $0.status == "pending" }.count
            let active = parcels.filter { ["assigned","in_transit","out_for_delivery"].contains($0.status) }.count
            let delivered = parcels.filter { $0.status == "delivered" }.count
            let activeRoutes = routes.filter { $0.status == "active" }.count
            addStatCard(value: "\(pending)", label: "Pending", color: Theme.warning)
            addStatCard(value: "\(active)", label: "Active", color: Theme.primary)
            addStatCard(value: "\(delivered)", label: "Delivered", color: Theme.success)
            if !routes.isEmpty {
                let routesCard = makeStatCard(value: "\(activeRoutes)", label: "Active Routes", color: .systemPurple)
                stackView.addArrangedSubview(routesCard)
            }

        default:
            break
        }
    }

    private func addStatCard(value: String, label: String, color: UIColor) {
        let card = makeStatCard(value: value, label: label, color: color)
        statsStack.addArrangedSubview(card)
    }

    private func makeStatCard(value: String, label: String, color: UIColor) -> UIView {
        let card = UIView()
        card.backgroundColor = Theme.card
        card.layer.cornerRadius = 10
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.05
        card.layer.shadowOffset = CGSize(width: 0, height: 2)
        card.layer.shadowRadius = 4

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 28, weight: .bold)
        valueLabel.textColor = color
        valueLabel.textAlignment = .center

        let nameLabel = UILabel()
        nameLabel.text = label
        nameLabel.font = .systemFont(ofSize: 11, weight: .medium)
        nameLabel.textColor = .secondaryLabel
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 2

        let stack = UIStackView.vertical(spacing: 4)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(valueLabel)
        stack.addArrangedSubview(nameLabel)

        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -8),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 90),
        ])

        return card
    }
}
