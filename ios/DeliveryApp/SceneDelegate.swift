import UIKit
import CometChatUIKitSwift

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)

        // Initialize CometChat UIKit — credentials from environment (never committed to git)
        let appID   = ProcessInfo.processInfo.environment["COMETCHAT_APP_ID"]  ?? ""
        let authKey = ProcessInfo.processInfo.environment["COMETCHAT_AUTH_KEY"] ?? ""
        let region  = ProcessInfo.processInfo.environment["COMETCHAT_REGION"]   ?? "us"

        let uiKitSettings = UIKitSettings()
            .set(appID: appID)
            .set(authKey: authKey)
            .set(region: region)
            .subscribePresenceForAllUsers()
            .enable(inAppIncomingCall: true)
            .build()

        CometChatUIKit.init(uiKitSettings: uiKitSettings) { result in
            switch result {
            case .success:
                // Restore CometChat session when the app already has a valid backend session
                if let ccToken = AuthService.shared.cometchatAuthToken {
                    CometChatUIKit.login(authToken: ccToken) { _ in }
                }
            case .failure(let error):
                print("[CometChat] init failed: \(error)")
            }
        }

        let rootVC: UIViewController
        if AuthService.shared.isLoggedIn, let user = AuthService.shared.currentUser {
            rootVC = MainTabBarController(user: user)
        } else {
            let nav = UINavigationController(rootViewController: LoginViewController())
            nav.setNavigationBarHidden(true, animated: false)
            rootVC = nav
        }

        window?.rootViewController = rootVC
        window?.makeKeyAndVisible()
    }
}
