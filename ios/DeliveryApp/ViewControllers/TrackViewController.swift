import UIKit

final class TrackViewController: UIViewController {

    private let user: User
    private var parcel: Parcel?
    private var events: [ParcelEvent] = []

    private let scrollView = UIScrollView()
    private let mainStack = UIStackView.vertical(spacing: 16)
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let emptyLabel: UILabel = {
        let l = UILabel()
        l.text = "No active delivery found"
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.font = .systemFont(ofSize: 16)
        l.numberOfLines = 2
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
        title = "Track My Delivery"
        view.backgroundColor = Theme.surface
        setupLayout()
        loadParcel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadParcel()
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

        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])

        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)
        NSLayoutConstraint.activate([
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
        ])
    }

    private func loadParcel() {
        loadingIndicator.startAnimating()
        emptyLabel.isHidden = true

        APIClient.shared.getParcels(customerUid: user.uid) { [weak self] result in
            guard let self = self else { return }
            self.loadingIndicator.stopAnimating()

            switch result {
            case .success(let response):
                let activeParcel = response.data.first(where: {
                    !["delivered", "failed"].contains($0.status)
                }) ?? response.data.first
                self.parcel = activeParcel
                if let parcel = activeParcel {
                    self.loadEvents(parcelId: parcel.id)
                    self.renderParcel(parcel)
                } else {
                    self.emptyLabel.isHidden = false
                }
            case .failure(let error):
                self.showError(error.localizedDescription)
            }
        }
    }

    private func loadEvents(parcelId: String) {
        APIClient.shared.getParcelEvents(parcelId: parcelId) { [weak self] result in
            if case .success(let response) = result {
                self?.events = response.data
                self?.refreshTimeline()
            }
        }
    }

    private func renderParcel(_ parcel: Parcel) {
        mainStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        mainStack.addArrangedSubview(makeStatusHeroCard(parcel))
        mainStack.addArrangedSubview(makeInfoCard(parcel))
        mainStack.addArrangedSubview(makeActionsCard(parcel))
        mainStack.addArrangedSubview(makeTimelinePlaceholder())
    }

    private func refreshTimeline() {
        guard parcel != nil else { return }
        if let last = mainStack.arrangedSubviews.last {
            last.removeFromSuperview()
        }
        mainStack.addArrangedSubview(makeTimelineCard())
    }

    private func makeStatusHeroCard(_ parcel: Parcel) -> UIView {
        let card = makeCard()
        card.backgroundColor = Theme.statusColor(for: parcel.status)

        let iconView = UIImageView(image: UIImage(systemName: Theme.statusIcon(for: parcel.status)))
        iconView.tintColor = .white
        iconView.widthAnchor.constraint(equalToConstant: 48).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 48).isActive = true
        iconView.contentMode = .scaleAspectFit

        let statusLabel = UILabel()
        statusLabel.text = parcel.parcelStatus.displayName
        statusLabel.font = .systemFont(ofSize: 22, weight: .bold)
        statusLabel.textColor = .white
        statusLabel.textAlignment = .center

        let trackingLabel = UILabel()
        trackingLabel.text = parcel.trackingNumber
        trackingLabel.font = .systemFont(ofSize: 13)
        trackingLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        trackingLabel.textAlignment = .center

        let etaLabel = UILabel()
        etaLabel.text = "ETA: \(parcel.estimatedDelivery.isoDateFormatted())"
        etaLabel.font = .systemFont(ofSize: 13)
        etaLabel.textColor = UIColor.white.withAlphaComponent(0.9)
        etaLabel.textAlignment = .center

        let stack = UIStackView.vertical(spacing: 8)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(statusLabel)
        stack.addArrangedSubview(trackingLabel)
        stack.addArrangedSubview(etaLabel)

        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 24, left: 16, bottom: 24, right: 16))
        return card
    }

    private func makeInfoCard(_ parcel: Parcel) -> UIView {
        let card = makeCard()
        let stack = UIStackView.vertical(spacing: 8)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))

        stack.addArrangedSubview(makeSectionTitle("Delivery Info"))
        stack.addArrangedSubview(makeRow("From", parcel.pickupAddress))
        stack.addArrangedSubview(makeRow("To", parcel.deliveryAddress))
        stack.addArrangedSubview(makeRow("Package", parcel.description))
        return card
    }

    private func makeActionsCard(_ parcel: Parcel) -> UIView {
        let card = makeCard()
        let stack = UIStackView.vertical(spacing: 10)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))

        stack.addArrangedSubview(makeSectionTitle("Contact"))

        let msgBtn = makeActionButton(title: "Message Courier", systemImage: "message.fill", color: Theme.primary)
        msgBtn.addTarget(self, action: #selector(messageCourierTapped), for: .touchUpInside)
        stack.addArrangedSubview(msgBtn)

        let callBtn = makeActionButton(title: "Call Courier", systemImage: "phone.fill", color: Theme.success)
        callBtn.addTarget(self, action: #selector(callCourierTapped), for: .touchUpInside)
        stack.addArrangedSubview(callBtn)

        return card
    }

    private func makeTimelinePlaceholder() -> UIView {
        let card = makeCard()
        let label = UILabel()
        label.text = "Loading events..."
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 13)
        label.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            label.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
        ])
        return card
    }

    private func makeTimelineCard() -> UIView {
        let card = makeCard()
        let stack = UIStackView.vertical(spacing: 12)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))

        stack.addArrangedSubview(makeSectionTitle("Status History"))

        if events.isEmpty {
            let empty = UILabel()
            empty.text = "No events yet"
            empty.textColor = .secondaryLabel
            empty.font = .systemFont(ofSize: 13)
            stack.addArrangedSubview(empty)
        } else {
            for event in events {
                stack.addArrangedSubview(makeEventRow(event))
            }
        }
        return card
    }

    @objc private func messageCourierTapped() {
        guard let courierUid = parcel?.courierUid else {
            showAlert(title: "Not Assigned", message: "No courier has been assigned to your delivery yet.")
            return
        }
        let chatVC = ChatViewController(user: user, targetUid: courierUid)
        navigationController?.pushViewController(chatVC, animated: true)
    }

    @objc private func callCourierTapped() {
        guard parcel?.courierUid != nil else {
            showAlert(title: "Not Assigned", message: "No courier has been assigned to your delivery yet.")
            return
        }
        let chatVC = ChatViewController(user: user, targetUid: parcel?.courierUid)
        chatVC.title = "Call Courier"
        navigationController?.pushViewController(chatVC, animated: true)
    }

    // MARK: - Helpers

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

    private func makeSectionTitle(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .systemFont(ofSize: 14, weight: .semibold)
        l.textColor = .secondaryLabel
        return l
    }

    private func makeRow(_ key: String, _ value: String) -> UIView {
        let hStack = UIStackView.horizontal(spacing: 8)
        let keyLabel = UILabel()
        keyLabel.text = key
        keyLabel.font = .systemFont(ofSize: 13, weight: .medium)
        keyLabel.textColor = .secondaryLabel
        keyLabel.widthAnchor.constraint(equalToConstant: 80).isActive = true
        keyLabel.setContentHuggingPriority(.required, for: .horizontal)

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

        let timeLabel = UILabel()
        timeLabel.text = event.occurredAt.isoDateFormatted()
        timeLabel.font = .systemFont(ofSize: 11)
        timeLabel.textColor = .secondaryLabel

        vStack.addArrangedSubview(typeLabel)
        vStack.addArrangedSubview(timeLabel)

        hStack.addArrangedSubview(dot)
        hStack.addArrangedSubview(vStack)
        return hStack
    }

    private func makeActionButton(title: String, systemImage: String, color: UIColor) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.image = UIImage(systemName: systemImage)
        config.imagePadding = 8
        config.baseBackgroundColor = color
        config.cornerStyle = .medium
        let btn = UIButton(configuration: config)
        btn.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return btn
    }
}
