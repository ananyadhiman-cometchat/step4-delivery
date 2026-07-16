import UIKit
import CometChatUIKitSwift
import CometChatSDK

final class MainTabBarController: UITabBarController, CometChatCallDelegate {

    private let user: User
    private var didDemoCall = false   // -DEMO_CALL must fire ONCE — viewDidAppear re-fires when the call
                                      // screen dismisses, which otherwise re-places the call in a loop.
    private var demoCallButtons: CometChatCallButtons?   // retains the kit call-flow driver for -DEMO_CALL
    private var autoAccepting = false  // -DEMO_AUTOACCEPT: auto-accept the next real incoming call (crash test)
    private var autoAcceptEnabled = false
    private weak var incomingOverlay: UIView?   // hidden until a REAL incoming call arrives (see viewDidLoad)

    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
        tabBar.tintColor = Theme.primary
        mountIncomingCallOverlay()
        // Always listen for call state so the incoming overlay is shown ONLY for a real call and hidden
        // otherwise. On iOS 26 the kit renders a phantom empty incoming banner at mount that otherwise sits
        // stuck at the top of the app. -DEMO_AUTOACCEPT additionally auto-accepts (pipeline native↔native).
        // IMPORTANT: registration must wait for CometChat init/login — this VC appears BEFORE the async
        // CometChatUIKit.init in SceneDelegate completes, and a listener added pre-init never fires
        // (the symptom: a real incoming call shows NO toast because the reveal listener is dead).
        autoAcceptEnabled = ProcessInfo.processInfo.arguments.contains("-DEMO_AUTOACCEPT")
        registerCallListener(attempt: 0)
    }

    private func registerCallListener(attempt: Int) {
        guard attempt < 30 else { NSLog("[calls] gave up registering listener (no CometChat login)"); return }
        guard CometChat.getLoggedInUser() != nil else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.registerCallListener(attempt: attempt + 1)
            }
            return
        }
        CometChat.addCallListener("incoming-visibility", self)
        NSLog("[calls] listener registered (post-login, attempt \(attempt))")
    }

    private func setOverlayHidden(_ hidden: Bool) {
        DispatchQueue.main.async { [weak self] in self?.incomingOverlay?.isHidden = hidden }
    }

    @objc func onIncomingCallReceived(incomingCall: Call?, error: CometChatException?) {
        guard let sessionID = incomingCall?.sessionID else { return }
        NSLog("[calls] incoming call received (\(sessionID)) — revealing toast")
        setOverlayHidden(false)   // reveal the real incoming toast
        guard autoAcceptEnabled, !autoAccepting else { return }
        autoAccepting = true
        NSLog("[demo-call] auto-accepting incoming call \(sessionID)")
        CometChat.acceptCall(sessionID: sessionID) { [weak self] acceptedCall in
            DispatchQueue.main.async {
                guard let self, let acceptedCall = acceptedCall else { NSLog("[demo-call] acceptCall returned nil"); self?.autoAccepting = false; return }
                NSLog("[demo-call] accepted — presenting ongoing")
                let ongoing = CometChatOngoingCall()
                ongoing.set(sessionId: acceptedCall.sessionID ?? sessionID)
                ongoing.modalPresentationStyle = .fullScreen
                (self.presentedViewController ?? self).present(ongoing, animated: true)
            }
        } onError: { [weak self] err in
            NSLog("[demo-call] acceptCall error: \(String(describing: err?.errorDescription))"); self?.autoAccepting = false
        }
    }

    // A real call is over/gone → hide the overlay again so no phantom banner lingers.
    @objc func onIncomingCallCancelled(canceledCall: Call?, error: CometChatException?) { setOverlayHidden(true) }
    @objc func onCallEndedMessageReceived(endedCall: Call?, error: CometChatException?) { autoAccepting = false; setOverlayHidden(true) }
    @objc func onOutgoingCallRejected(rejectedCall: Call?, error: CometChatException?) { setOverlayHidden(true) }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Demo/automation hooks (no-op without the args): select a tab and/or open a 1:1 conversation
        // directly, so the pipeline (and this simulator demo) can capture the chat + call-button UI
        // without UI-tap/Accessibility infra. -DEMO_CHAT reuses ChatViewController's targetUid deep-link.
        let args = ProcessInfo.processInfo.arguments
        func messagesTabIndex() -> Int? {
            viewControllers?.firstIndex { ($0 as? UINavigationController)?.tabBarItem.title?.lowercased().contains("message") ?? false }
        }
        if let i = args.firstIndex(of: "-DEMO_TAB"), i + 1 < args.count {
            let want = args[i + 1].lowercased()
            if let idx = viewControllers?.firstIndex(where: { ($0 as? UINavigationController)?.tabBarItem.title?.lowercased().contains(want) ?? false }) {
                selectedIndex = idx
            }
        }
        if let i = args.firstIndex(of: "-DEMO_CHAT"), i + 1 < args.count,
           let idx = messagesTabIndex(), let nav = viewControllers?[idx] as? UINavigationController {
            selectedIndex = idx
            nav.pushViewController(ChatViewController(user: user, targetUid: args[i + 1]), animated: false)
        }
        // -DEMO_CALL <uid> [voice|video]: programmatically place an outgoing call and present the kit's
        // outgoing-call screen — lets the pipeline/demo drive a native↔native call without a simulator tap.
        if let i = args.firstIndex(of: "-DEMO_CALL"), i + 1 < args.count, !didDemoCall {
            didDemoCall = true            // one-shot — never re-place the call on a later viewDidAppear
            let uid = args[i + 1]
            let isVideo = (i + 2 < args.count && args[i + 2].lowercased() == "video")
            // Place the call via the KIT's CometChatCallButtons flow (NOT raw initiateCall): it starts the
            // caller's own media session and drives the outgoing→ongoing→WebRTC transition internally, so
            // the call actually CONNECTS when the callee accepts. Wait for login first (async).
            func placeCall(_ attempt: Int) {
                guard attempt < 15 else { NSLog("[demo-call] gave up — CometChat never logged in"); return }
                guard CometChat.getLoggedInUser() != nil else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { placeCall(attempt + 1) }
                    return
                }
                CometChat.getUser(UID: uid) { [weak self] ccUser in
                    // CometChat callbacks fire off the main thread — hop to main for UI.
                    DispatchQueue.main.async {
                        guard let self, let ccUser = ccUser else { NSLog("[demo-call] target user \(uid) not found"); return }
                        NSLog("[demo-call] placing kit \(isVideo ? "video" : "voice") call to \(uid)")
                        let buttons = CometChatCallButtons(width: 80, height: 40)
                        buttons.set(controller: self)
                        buttons.set(user: ccUser)
                        self.demoCallButtons = buttons              // retain — else the call flow is torn down
                        if isVideo { buttons.onVideoCall(user: ccUser) } else { buttons.onVoiceCall(user: ccUser) }
                    }
                } onError: { err in NSLog("[demo-call] getUser error: \(String(describing: err?.errorDescription))") }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { placeCall(0) }
        }
    }

    private func setupTabs() {
        let role = user.userRole

        var tabs: [UIViewController] = []

        switch role {
        case .customer:
            tabs = [
                makeNav(TrackViewController(user: user),    title: "My Parcel", image: "location.circle"),
                makeNav(ChatViewController(user: user),     title: "Messages",  image: "message"),
                makeNav(ProfileViewController(user: user),  title: "Profile",   image: "person.circle"),
            ]
        case .courier:
            tabs = [
                makeNav(DashboardViewController(user: user),    title: "Dashboard",  image: "square.grid.2x2"),
                makeNav(ParcelListViewController(user: user),   title: "My Parcels", image: "shippingbox"),
                makeNav(ChatViewController(user: user),         title: "Messages",   image: "message"),
                makeNav(ProfileViewController(user: user),      title: "Profile",    image: "person.circle"),
            ]
        case .admin, .dispatcher:
            tabs = [
                makeNav(DashboardViewController(user: user),    title: "Dashboard", image: "square.grid.2x2"),
                makeNav(ParcelListViewController(user: user),   title: "Parcels",   image: "shippingbox"),
                makeNav(RouteListViewController(user: user),    title: "Routes",    image: "map"),
                makeNav(ChatViewController(user: user),         title: "Messages",  image: "message"),
                makeNav(ProfileViewController(user: user),      title: "Profile",   image: "person.circle"),
            ]
        default:
            tabs = [
                makeNav(DashboardViewController(user: user),    title: "Dashboard", image: "square.grid.2x2"),
                makeNav(ProfileViewController(user: user),      title: "Profile",   image: "person.circle"),
            ]
        }

        viewControllers = tabs
    }

    private func makeNav(_ vc: UIViewController, title: String, image: String) -> UINavigationController {
        vc.navigationItem.title = title
        let nav = UINavigationController(rootViewController: vc)
        nav.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: image), tag: 0)
        nav.navigationBar.prefersLargeTitles = false
        return nav
    }

    // Mount the kit's incoming-call overlay above all tabs so foreground calls ring on any screen
    // (additive calls mode). Hosted in a PASSTHROUGH container: the overlay's view is full-screen, so
    // without this a rendered/lingering incoming-call toast intercepts EVERY touch and locks the whole
    // app. The passthrough forwards touches only to the overlay's actual rendered content (the toast +
    // accept/decline); transparent/idle areas fall through to the app underneath.
    private func mountIncomingCallOverlay() {
        let incomingCall = CometChatIncomingCall()
        addChild(incomingCall)
        let container = CallOverlayPassthroughView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = .clear
        container.isHidden = true          // shown only when a REAL incoming call arrives (viewDidLoad listener)
        incomingOverlay = container
        view.addSubview(container)
        incomingCall.view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(incomingCall.view)
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: view.topAnchor),
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            incomingCall.view.topAnchor.constraint(equalTo: container.topAnchor),
            incomingCall.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            incomingCall.view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            incomingCall.view.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])
        incomingCall.didMove(toParent: self)
    }
}

/// Full-screen host for the incoming-call overlay that lets touches pass THROUGH its transparent/idle
/// areas — only the overlay's rendered toast content captures touches. Without this the overlay's
/// full-screen view intercepts every touch, so a lingering incoming-call toast makes the whole app
/// unusable.
private final class CallOverlayPassthroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        // Fall through when the touch lands on nothing, on the container itself, or on the overlay's
        // (transparent) root view — i.e. anywhere that isn't an actual rendered toast control.
        if hit == nil || hit === self || hit === subviews.first { return nil }
        return hit
    }
}
