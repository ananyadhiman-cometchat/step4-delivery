import UIKit

final class ProfileViewController: UIViewController {

    private let user: User

    private let scrollView = UIScrollView()
    private let mainStack = UIStackView.vertical(spacing: 16)

    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Profile"
        view.backgroundColor = Theme.surface
        setupLayout()
        setupLogoutButton()
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.pinToSafeArea(of: view)

        mainStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            mainStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            mainStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32),
        ])

        mainStack.addArrangedSubview(makeAvatarSection())
        mainStack.addArrangedSubview(makeInfoCard())
        mainStack.addArrangedSubview(makeAccountCard())
    }

    private func makeAvatarSection() -> UIView {
        let container = UIView()

        let avatarView = UIView()
        avatarView.backgroundColor = Theme.primary
        avatarView.layer.cornerRadius = 44
        avatarView.translatesAutoresizingMaskIntoConstraints = false

        let initials = user.name.components(separatedBy: " ")
            .compactMap { $0.first }
            .prefix(2)
            .map(String.init)
            .joined()

        let initialsLabel = UILabel()
        initialsLabel.text = initials.uppercased()
        initialsLabel.font = .systemFont(ofSize: 28, weight: .bold)
        initialsLabel.textColor = .white
        initialsLabel.translatesAutoresizingMaskIntoConstraints = false

        avatarView.addSubview(initialsLabel)

        let nameLabel = UILabel()
        nameLabel.text = user.name
        nameLabel.font = .systemFont(ofSize: 20, weight: .bold)
        nameLabel.textColor = .label
        nameLabel.textAlignment = .center

        let roleBadge = UILabel()
        roleBadge.text = "  \(user.role.capitalized)  "
        roleBadge.font = .systemFont(ofSize: 12, weight: .semibold)
        roleBadge.textColor = .white
        roleBadge.backgroundColor = Theme.primary
        roleBadge.layer.cornerRadius = 4
        roleBadge.layer.masksToBounds = true
        roleBadge.textAlignment = .center

        let stack = UIStackView.vertical(spacing: 10)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(avatarView)
        stack.addArrangedSubview(nameLabel)
        stack.addArrangedSubview(roleBadge)

        container.addSubview(stack)
        stack.pinToEdges(of: container, insets: UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0))

        NSLayoutConstraint.activate([
            avatarView.widthAnchor.constraint(equalToConstant: 88),
            avatarView.heightAnchor.constraint(equalToConstant: 88),
            initialsLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            initialsLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
        ])

        return container
    }

    private func makeInfoCard() -> UIView {
        let card = makeCard()
        let stack = UIStackView.vertical(spacing: 12)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))

        stack.addArrangedSubview(makeSectionTitle("Account Info"))
        stack.addArrangedSubview(makeRow(icon: "envelope.fill", label: "Email", value: user.email))
        stack.addArrangedSubview(makeRow(icon: "person.fill", label: "UID", value: user.uid))
        stack.addArrangedSubview(makeRow(icon: "shield.fill", label: "Role", value: user.role.capitalized))
        if let phone = user.phone {
            stack.addArrangedSubview(makeRow(icon: "phone.fill", label: "Phone", value: phone))
        }
        stack.addArrangedSubview(makeRow(icon: "checkmark.circle.fill", label: "Status", value: user.status?.capitalized ?? "Active"))

        return card
    }

    private func makeAccountCard() -> UIView {
        let card = makeCard()
        let stack = UIStackView.vertical(spacing: 10)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        stack.pinToEdges(of: card, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))

        stack.addArrangedSubview(makeSectionTitle("Session"))

        var config = UIButton.Configuration.filled()
        config.title = "Sign Out"
        config.image = UIImage(systemName: "rectangle.portrait.and.arrow.right")
        config.imagePadding = 8
        config.baseBackgroundColor = Theme.danger
        config.cornerStyle = .medium
        let logoutBtn = UIButton(configuration: config)
        logoutBtn.heightAnchor.constraint(equalToConstant: 44).isActive = true
        logoutBtn.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
        stack.addArrangedSubview(logoutBtn)

        return card
    }

    private func setupLogoutButton() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "rectangle.portrait.and.arrow.right"),
            style: .plain,
            target: self,
            action: #selector(logoutTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = Theme.danger
    }

    @objc private func logoutTapped() {
        showConfirm(title: "Sign Out", message: "Are you sure you want to sign out?", confirmTitle: "Sign Out") {
            AuthService.shared.logout()
            let loginNav = UINavigationController(rootViewController: LoginViewController())
            loginNav.setNavigationBarHidden(true, animated: false)
            if let scene = self.view.window?.windowScene,
               let delegate = scene.delegate as? SceneDelegate {
                delegate.window?.rootViewController = loginNav
            }
        }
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

    private func makeSectionTitle(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text.uppercased()
        l.font = .systemFont(ofSize: 11, weight: .semibold)
        l.textColor = .secondaryLabel
        return l
    }

    private func makeRow(icon: String, label: String, value: String) -> UIView {
        let hStack = UIStackView.horizontal(spacing: 12)

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = Theme.primary
        iconView.widthAnchor.constraint(equalToConstant: 20).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 20).isActive = true
        iconView.contentMode = .scaleAspectFit

        let vStack = UIStackView.vertical(spacing: 2)
        let labelView = UILabel()
        labelView.text = label
        labelView.font = .systemFont(ofSize: 11, weight: .medium)
        labelView.textColor = .secondaryLabel

        let valueView = UILabel()
        valueView.text = value
        valueView.font = .systemFont(ofSize: 14)
        valueView.textColor = .label
        valueView.numberOfLines = 1

        vStack.addArrangedSubview(labelView)
        vStack.addArrangedSubview(valueView)

        hStack.addArrangedSubview(iconView)
        hStack.addArrangedSubview(vStack)
        return hStack
    }
}

