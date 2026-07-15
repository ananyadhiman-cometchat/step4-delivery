import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)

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
