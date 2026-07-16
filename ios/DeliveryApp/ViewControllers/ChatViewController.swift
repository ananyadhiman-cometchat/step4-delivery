import UIKit
import CometChatUIKitSwift
import CometChatSDK

// Disambiguate CometChat SDK types from the app's own User struct
typealias CCUser  = CometChatSDK.User
typealias CCGroup = CometChatSDK.Group

// MARK: - ChatViewController
//
// Renders CometChatConversations for the Messages tab (when targetUid is nil).
// When targetUid is provided (direct navigation from Parcel/Track screens), fetches
// the CometChat user by UID and embeds MessagesVC directly.

final class ChatViewController: UIViewController {

    private let appUser: User      // DeliveryApp.User (the logged-in user)
    private let targetUid: String?
    private var didHandleTarget = false

    init(user: User, targetUid: String? = nil) {
        self.appUser   = user
        self.targetUid = targetUid
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.surface

        if targetUid != nil {
            title = "Conversation"
        } else {
            title = "Messages"
            embedConversations()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Navigate directly to a 1:1 conversation when targetUid is supplied
        if let uid = targetUid, !didHandleTarget {
            didHandleTarget = true
            openConversation(with: uid)
        }
    }

    // MARK: - Conversations list (Messages tab)

    private func embedConversations() {
        let conversationsVC = CometChatConversations()
        conversationsVC.view.accessibilityIdentifier = "conversations-screen"

        conversationsVC.set(onItemClick: { [weak self] conversation, _ in
            guard let self else { return }
            let messagesVC = MessagesVC()
            if let user  = conversation.conversationWith as? CCUser  { messagesVC.chatUser  = user  }
            if let group = conversation.conversationWith as? CCGroup { messagesVC.chatGroup = group }
            messagesVC.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(messagesVC, animated: true)
        })

        addChild(conversationsVC)
        conversationsVC.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(conversationsVC.view)
        NSLayoutConstraint.activate([
            conversationsVC.view.topAnchor.constraint(equalTo: view.topAnchor),
            conversationsVC.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            conversationsVC.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            conversationsVC.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        conversationsVC.didMove(toParent: self)
    }

    // MARK: - Direct 1:1 conversation (targetUid)

    private func openConversation(with uid: String) {
        CometChat.getUser(UID: uid) { [weak self] ccUser in
            guard let self, let ccUser = ccUser else { return }
            // CometChat SDK callbacks fire on a BACKGROUND thread — all UIKit work must hop to main,
            // else UIKit asserts "Call must be made on main thread" and the app crashes.
            DispatchQueue.main.async {
                let messagesVC = MessagesVC()
                messagesVC.chatUser = ccUser
                self.navigationController?.pushViewController(messagesVC, animated: true)
            }
        } onError: { [weak self] _ in
            // Fallback: show all conversations (also a UIKit mutation → main thread)
            DispatchQueue.main.async { self?.embedConversations() }
        }
    }
}

// MARK: - MessagesVC
//
// Composes CometChatMessageHeader + CometChatMessageList + CometChatMessageComposer
// for a 1:1 or group conversation.
// CometChatMessageHeader exposes voice/video call buttons (CometChatCallButtons)
// when CometChatCallsSDK is bundled in CometChatUIKitSwift.

final class MessagesVC: UIViewController {

    var chatUser:  CCUser?
    var chatGroup: CCGroup?

    // MARK: - CometChat Components

    private lazy var headerView: CometChatMessageHeader = {
        let v = CometChatMessageHeader()
        v.translatesAutoresizingMaskIntoConstraints = false
        if let user  = chatUser  { v.set(user: user)   }
        if let group = chatGroup { v.set(group: group) }
        v.set(controller: self)
        return v
    }()

    private lazy var messageListView: CometChatMessageList = {
        let list = CometChatMessageList()
        list.translatesAutoresizingMaskIntoConstraints = false
        if let user  = chatUser  { list.set(user: user)   }
        if let group = chatGroup { list.set(group: group) }
        list.set(controller: self)
        return list
    }()

    private lazy var composerView: CometChatMessageComposer = {
        let composer = CometChatMessageComposer()
        composer.translatesAutoresizingMaskIntoConstraints = false
        if let user  = chatUser  { composer.set(user: user)   }
        if let group = chatGroup { composer.set(group: group) }
        composer.set(controller: self)
        return composer
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationController?.setNavigationBarHidden(true, animated: false)
        setupLayout()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }

    // MARK: - Layout

    private func setupLayout() {
        [headerView, messageListView, composerView].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            // Header pinned to safe area top; explicit height prevents auto-layout collapse
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 56),

            // Message list fills space between header and composer
            messageListView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            messageListView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            messageListView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            messageListView.bottomAnchor.constraint(equalTo: composerView.topAnchor),

            // Composer pinned to bottom (kit manages keyboard avoidance internally)
            composerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            composerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            composerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }
}
