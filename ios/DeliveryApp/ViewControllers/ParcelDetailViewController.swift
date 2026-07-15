import UIKit

final class ParcelDetailViewController: UIViewController {

    private var parcel: Parcel
    private let user: User
    private var events: [ParcelEvent] = []
    private var users: [User] = []

    private let scrollView = UIScrollView()
    private let mainStack = UIStackView.vertical(spacing: 16)
    private let statusLabel = UILabel()
    private let stepperStack = UIStackView.horizontal(spacing: 0)
    private let timelineStack = UIStackView.vertical(spacing: 0)
    private let actionsCard = UIView()

    init(parcel: Parcel, user: User) {
        self.parcel = parcel
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = parcel.trackingNumber
        view.backgroundColor = Theme.surface
        setupLayout()
        loadData()
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.pinToSafeArea(of: view)

        mainStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
            mainStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            mainStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32),
        ])

        mainStack.addArrangedSubview(makeInfoCard())
        mainStack.addArrangedSubview(makeStepperCard())
        mainStack.addArrangedSubview(makeActionsCard())
        mainStack.addArrangedSubview(makeTimelineCard())
    }

    private func makeInfoCard() -> UIView {
        let card = makeCard()
        let stack = UIStackView.vertical(spacing: 8)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))

        stack.addArrangedSubview(makeRow("Tracking", parcel.trackingNumber))
        stack.addArrangedSubview(makeRow("Status", parcel.parcelStatus.displayName))
        stack.addArrangedSubview(makeRow("Description", parcel.description))
        stack.addArrangedSubview(makeRow("Value", "$\(parcel.declaredValue)"))
        stack.addArrangedSubview(makeRow("From", parcel.pickupAddress))
        stack.addArrangedSubview(makeRow("To", parcel.deliveryAddress))
        stack.addArrangedSubview(makeRow("Customer", parcel.customerName ?? parcel.customerUid))
        if let courier = parcel.courierName ?? parcel.courierUid {
            stack.addArrangedSubview(makeRow("Courier", courier))
        }
        stack.addArrangedSubview(makeRow("ETA", parcel.estimatedDelivery.isoDateFormatted()))
        if let delivered = parcel.deliveredAt {
            stack.addArrangedSubview(makeRow("Delivered", delivered.isoDateFormatted()))
        }
        return card
    }

    private func makeStepperCard() -> UIView {
        let card = makeCard()
        let titleLabel = UILabel()
        titleLabel.text = "Status Progress"
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .secondaryLabel

        let container = UIStackView.vertical(spacing: 12)
        container.translatesAutoresizingMaskIntoConstraints = false
        container.addArrangedSubview(titleLabel)
        container.addArrangedSubview(buildStepper())

        card.addSubview(container)
        container.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))
        return card
    }

    private func buildStepper() -> UIView {
        let statuses = ParcelStatus.orderedStatuses
        let currentIndex = statuses.firstIndex(where: { $0.rawValue == parcel.status }) ?? 0

        let stack = UIStackView.horizontal(spacing: 0)
        stack.distribution = .fillEqually

        for (i, status) in statuses.enumerated() {
            let isCompleted = i <= currentIndex
            let step = makeStep(status: status, isCompleted: isCompleted, isLast: i == statuses.count - 1)
            stack.addArrangedSubview(step)
        }
        return stack
    }

    private func makeStep(status: ParcelStatus, isCompleted: Bool, isLast: Bool) -> UIView {
        let container = UIView()

        let circle = UIView()
        circle.translatesAutoresizingMaskIntoConstraints = false
        circle.layer.cornerRadius = 12
        circle.layer.borderWidth = 2
        circle.layer.borderColor = (isCompleted ? Theme.primary : UIColor.systemGray4).cgColor
        circle.backgroundColor = isCompleted ? Theme.primary : .systemBackground

        let icon = UIImageView(image: UIImage(systemName: isCompleted ? "checkmark" : "circle"))
        icon.tintColor = isCompleted ? .white : .systemGray4
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = status.displayName
        label.font = .systemFont(ofSize: 9, weight: .medium)
        label.textColor = isCompleted ? Theme.primary : .systemGray3
        label.textAlignment = .center
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false

        let line = UIView()
        line.translatesAutoresizingMaskIntoConstraints = false
        line.backgroundColor = isCompleted && !isLast ? Theme.primary : .systemGray4

        container.addSubview(circle)
        circle.addSubview(icon)
        container.addSubview(label)
        if !isLast { container.addSubview(line) }

        NSLayoutConstraint.activate([
            circle.topAnchor.constraint(equalTo: container.topAnchor),
            circle.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            circle.widthAnchor.constraint(equalToConstant: 24),
            circle.heightAnchor.constraint(equalToConstant: 24),
            icon.centerXAnchor.constraint(equalTo: circle.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: circle.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 12),
            icon.heightAnchor.constraint(equalToConstant: 12),
            label.topAnchor.constraint(equalTo: circle.bottomAnchor, constant: 4),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])

        if !isLast {
            NSLayoutConstraint.activate([
                line.leadingAnchor.constraint(equalTo: circle.trailingAnchor),
                line.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                line.centerYAnchor.constraint(equalTo: circle.centerYAnchor),
                line.heightAnchor.constraint(equalToConstant: 2),
            ])
        }

        return container
    }

    private func makeActionsCard() -> UIView {
        let role = user.userRole
        guard role != .smoke else { return UIView() }

        let card = makeCard()
        let stack = UIStackView.vertical(spacing: 10)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))

        let titleLabel = UILabel()
        titleLabel.text = "Actions"
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .secondaryLabel
        stack.addArrangedSubview(titleLabel)

        if role == .admin || role == .dispatcher {
            let assignBtn = makeActionButton(title: "Assign Courier", color: Theme.primary)
            assignBtn.addTarget(self, action: #selector(assignCourierTapped), for: .touchUpInside)
            stack.addArrangedSubview(assignBtn)
        }

        if role == .courier || role == .admin || role == .dispatcher {
            let updateBtn = makeActionButton(title: "Update Status", color: Theme.success)
            updateBtn.addTarget(self, action: #selector(updateStatusTapped), for: .touchUpInside)
            stack.addArrangedSubview(updateBtn)
        }

        if role == .customer {
            let msgBtn = makeActionButton(title: "Message Courier", color: Theme.primary)
            msgBtn.addTarget(self, action: #selector(messageCourierTapped), for: .touchUpInside)
            stack.addArrangedSubview(msgBtn)
        }

        return card
    }

    private func makeTimelineCard() -> UIView {
        let card = makeCard()
        let stack = UIStackView.vertical(spacing: 0)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))

        let titleLabel = UILabel()
        titleLabel.text = "Event Timeline"
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .secondaryLabel

        stack.addArrangedSubview(titleLabel)
        stack.setCustomSpacing(12, after: titleLabel)

        if events.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "Loading events..."
            emptyLabel.textColor = .secondaryLabel
            emptyLabel.font = .systemFont(ofSize: 13)
            stack.addArrangedSubview(emptyLabel)
        } else {
            for event in events {
                stack.addArrangedSubview(makeEventRow(event))
                stack.setCustomSpacing(12, after: stack.arrangedSubviews.last!)
            }
        }

        return card
    }

    // MARK: - Data Loading

    private func loadData() {
        APIClient.shared.getParcelEvents(parcelId: parcel.id) { [weak self] result in
            if case .success(let response) = result {
                self?.events = response.data
                self?.refreshTimeline()
            }
        }
        if user.userRole == .admin || user.userRole == .dispatcher {
            APIClient.shared.getUsers { [weak self] result in
                if case .success(let response) = result {
                    self?.users = response.data.filter { $0.role == "courier" }
                }
            }
        }
    }

    private func refreshTimeline() {
        mainStack.arrangedSubviews.last?.removeFromSuperview()
        mainStack.addArrangedSubview(makeTimelineCard())
    }

    // MARK: - Actions

    @objc private func assignCourierTapped() {
        let couriers = users.filter { $0.role == "courier" }
        guard !couriers.isEmpty else {
            showError("No couriers available. Load the Couriers list first.")
            return
        }
        let alert = UIAlertController(title: "Assign Courier", message: nil, preferredStyle: .actionSheet)
        for courier in couriers {
            alert.addAction(UIAlertAction(title: courier.name, style: .default) { [weak self] _ in
                self?.assignParcel(courierUid: courier.uid)
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func assignParcel(courierUid: String) {
        let update = ParcelUpdateRequest(status: "assigned", courierUid: courierUid, note: nil)
        APIClient.shared.patchParcel(id: parcel.id, update: update) { [weak self] result in
            switch result {
            case .success(let updated):
                self?.parcel = updated
                self?.showAlert(title: "Assigned", message: "Courier assigned successfully.")
                self?.refreshUI()
            case .failure(let error):
                self?.showError(error.localizedDescription)
            }
        }
    }

    @objc private func updateStatusTapped() {
        let nextStatuses: [String]
        switch parcel.status {
        case "pending":          nextStatuses = ["assigned", "failed"]
        case "assigned":         nextStatuses = ["in_transit", "failed"]
        case "in_transit":       nextStatuses = ["out_for_delivery", "failed"]
        case "out_for_delivery": nextStatuses = ["delivered", "failed"]
        default:                 nextStatuses = []
        }

        guard !nextStatuses.isEmpty else {
            showAlert(title: "Info", message: "This parcel is in a terminal state.")
            return
        }

        let alert = UIAlertController(title: "Update Status", message: nil, preferredStyle: .actionSheet)
        for status in nextStatuses {
            let displayName = ParcelStatus(rawValue: status)?.displayName ?? status
            alert.addAction(UIAlertAction(title: displayName, style: .default) { [weak self] _ in
                self?.patchStatus(status)
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func patchStatus(_ status: String) {
        let update = ParcelUpdateRequest(status: status, courierUid: nil, note: nil)
        APIClient.shared.patchParcel(id: parcel.id, update: update) { [weak self] result in
            switch result {
            case .success(let updated):
                self?.parcel = updated
                self?.showAlert(title: "Updated", message: "Status updated to \(updated.parcelStatus.displayName).")
                self?.refreshUI()
            case .failure(let error):
                self?.showError(error.localizedDescription)
            }
        }
    }

    @objc private func messageCourierTapped() {
        let chatVC = ChatViewController(user: user, targetUid: parcel.courierUid)
        navigationController?.pushViewController(chatVC, animated: true)
    }

    private func refreshUI() {
        mainStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        mainStack.addArrangedSubview(makeInfoCard())
        mainStack.addArrangedSubview(makeStepperCard())
        mainStack.addArrangedSubview(makeActionsCard())
        loadData()
    }

    // MARK: - Helpers

    private func makeRow(_ key: String, _ value: String) -> UIView {
        let hStack = UIStackView.horizontal(spacing: 8)
        let keyLabel = UILabel()
        keyLabel.text = key
        keyLabel.font = .systemFont(ofSize: 13, weight: .medium)
        keyLabel.textColor = .secondaryLabel
        keyLabel.setContentHuggingPriority(.required, for: .horizontal)
        keyLabel.widthAnchor.constraint(equalToConstant: 90).isActive = true

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 13)
        valueLabel.textColor = .label
        valueLabel.numberOfLines = 0

        hStack.addArrangedSubview(keyLabel)
        hStack.addArrangedSubview(valueLabel)
        return hStack
    }

    private func makeEventRow(_ event: ParcelEvent) -> UIView {
        let hStack = UIStackView.horizontal(spacing: 12)
        hStack.alignment = .top

        let dot = UIView()
        dot.backgroundColor = Theme.primary
        dot.layer.cornerRadius = 4
        dot.translatesAutoresizingMaskIntoConstraints = false
        dot.widthAnchor.constraint(equalToConstant: 8).isActive = true
        dot.heightAnchor.constraint(equalToConstant: 8).isActive = true

        let vStack = UIStackView.vertical(spacing: 2)
        let typeLabel = UILabel()
        typeLabel.text = event.eventType.replacingOccurrences(of: "_", with: " ").capitalized
        typeLabel.font = .systemFont(ofSize: 13, weight: .medium)
        typeLabel.textColor = .label

        let timeLabel = UILabel()
        timeLabel.text = event.occurredAt.isoDateFormatted()
        timeLabel.font = .systemFont(ofSize: 11)
        timeLabel.textColor = .secondaryLabel

        vStack.addArrangedSubview(typeLabel)
        vStack.addArrangedSubview(timeLabel)

        if let note = event.note, !note.isEmpty {
            let noteLabel = UILabel()
            noteLabel.text = note
            noteLabel.font = .systemFont(ofSize: 12)
            noteLabel.textColor = .secondaryLabel
            noteLabel.numberOfLines = 0
            vStack.addArrangedSubview(noteLabel)
        }

        hStack.addArrangedSubview(dot)
        hStack.addArrangedSubview(vStack)
        return hStack
    }

    private func makeActionButton(title: String, color: UIColor) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.baseBackgroundColor = color
        config.cornerStyle = .medium
        let btn = UIButton(configuration: config)
        btn.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return btn
    }

    private func makeCard() -> UIView {
        let v = UIView()
        v.backgroundColor = Theme.card
        v.layer.cornerRadius = 12
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.05
        v.layer.shadowOffset = CGSize(width: 0, height: 2)
        v.layer.shadowRadius = 4
        return v
    }
}
