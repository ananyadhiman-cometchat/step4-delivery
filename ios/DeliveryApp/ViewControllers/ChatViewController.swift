import UIKit

// Placeholder for CometChat integration (added in a later phase).
// CometChatConversations UIKit v5 will replace this placeholder.

final class ChatViewController: UIViewController {

    private let user: User
    private let targetUid: String?

    init(user: User, targetUid: String? = nil) {
        self.user = user
        self.targetUid = targetUid
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = targetUid != nil ? "Conversation" : "Messages"
        view.backgroundColor = Theme.surface
        setupPlaceholder()
    }

    private func setupPlaceholder() {
        let stack = UIStackView.vertical(spacing: 16)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView(image: UIImage(systemName: "message.fill"))
        iconView.tintColor = Theme.primary
        iconView.widthAnchor.constraint(equalToConstant: 64).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 64).isActive = true
        iconView.contentMode = .scaleAspectFit

        let titleLabel = UILabel()
        titleLabel.text = "Conversations"
        titleLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center

        let subtitleLabel = UILabel()
        subtitleLabel.text = "CometChat UIKit v5\nwill be integrated here"
        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2

        if let uid = targetUid {
            let targetLabel = UILabel()
            targetLabel.text = "Opening conversation with:\n\(uid)"
            targetLabel.font = .systemFont(ofSize: 13)
            targetLabel.textColor = .secondaryLabel
            targetLabel.textAlignment = .center
            targetLabel.numberOfLines = 2
            stack.addArrangedSubview(targetLabel)
        }

        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(subtitleLabel)

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
        ])
    }
}
