import UIKit

final class MainTabBarController: UITabBarController {

    private let user: User

    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
        tabBar.tintColor = Theme.primary
    }

    private func setupTabs() {
        let role = user.userRole

        var tabs: [UIViewController] = []

        switch role {
        case .customer:
            tabs = [
                makeNav(TrackViewController(user: user), title: "My Parcel", image: "location.circle"),
                makeNav(ChatViewController(user: user), title: "Messages", image: "message"),
                makeNav(ProfileViewController(user: user), title: "Profile", image: "person.circle"),
            ]
        case .courier:
            tabs = [
                makeNav(DashboardViewController(user: user), title: "Dashboard", image: "square.grid.2x2"),
                makeNav(ParcelListViewController(user: user), title: "My Parcels", image: "shippingbox"),
                makeNav(ChatViewController(user: user), title: "Messages", image: "message"),
                makeNav(ProfileViewController(user: user), title: "Profile", image: "person.circle"),
            ]
        case .admin, .dispatcher:
            tabs = [
                makeNav(DashboardViewController(user: user), title: "Dashboard", image: "square.grid.2x2"),
                makeNav(ParcelListViewController(user: user), title: "Parcels", image: "shippingbox"),
                makeNav(RouteListViewController(user: user), title: "Routes", image: "map"),
                makeNav(ChatViewController(user: user), title: "Messages", image: "message"),
                makeNav(ProfileViewController(user: user), title: "Profile", image: "person.circle"),
            ]
        default:
            tabs = [
                makeNav(DashboardViewController(user: user), title: "Dashboard", image: "square.grid.2x2"),
                makeNav(ProfileViewController(user: user), title: "Profile", image: "person.circle"),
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
}
