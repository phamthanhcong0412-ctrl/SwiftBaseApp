import UIKit

/// SceneDelegate — phụ trách 1 scene/window UI (iOS 13+). Sống cùng cửa sổ.
///
/// Vai trò:
///  - Dựng `UIWindow` + `rootViewController` (màn đầu tiên hiển thị).
///  - Nhận sự kiện vòng đời UI + deep link/universal link của riêng scene này.
///
/// Muốn đổi MÀN KHỞI ĐẦU của app → sửa hàm `willConnectTo` bên dưới.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    /// Window của scene này. Giữ strong reference để UIKit không giải phóng.
    var window: UIWindow?

    // MARK: - Setup window + root

    /// Gọi khi scene được tạo và sắp hiển thị. Nơi DUY NHẤT dựng window + root VC.
    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        // Deep link mở app từ trạng thái tắt (cold start).
        if let urlContext = connectionOptions.urlContexts.first {
            (UIApplication.shared.delegate as? AppDelegate)?.handleDeepLink(urlContext.url)
        }
        if let activity = connectionOptions.userActivities.first,
           activity.activityType == NSUserActivityTypeBrowsingWeb,
           let url = activity.webpageURL {
            (UIApplication.shared.delegate as? AppDelegate)?.handleUniversalLink(url)
        }

        // ===== Dựng root UI: TabBar gồm 2 tab =====
        let home = DemoHomeViewController(nibName: "DemoHomeViewController", bundle: nil)
        home.tabBarItem = UITabBarItem(title: "API", image: UIImage(systemName: "network"), tag: 0)

        let list = TodoListViewController(nibName: "TodoListViewController", bundle: nil)
        list.tabBarItem = UITabBarItem(title: "Danh sách", image: UIImage(systemName: "list.bullet"), tag: 1)

        let uiDemo = UIDemoViewController()
        uiDemo.tabBarItem = UITabBarItem(title: "UI", image: UIImage(systemName: "square.grid.2x2"), tag: 2)

        let formDemo = FormDemoViewController()
        formDemo.tabBarItem = UITabBarItem(title: "Form", image: UIImage(systemName: "square.and.pencil"), tag: 3)

        let tab = UITabBarController()
        tab.viewControllers = [UINavigationController(rootViewController: home),
                               UINavigationController(rootViewController: list),
                               UINavigationController(rootViewController: uiDemo),
                               UINavigationController(rootViewController: formDemo)]

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = tab
        window.makeKeyAndVisible()
        self.window = window
    }

    // MARK: - Deep link / Universal link (khi app ĐANG chạy)

    /// Mở bằng custom scheme / deeplink khi app đã chạy.
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }
        (UIApplication.shared.delegate as? AppDelegate)?.handleDeepLink(url)
    }

    /// Universal link (NSUserActivity) khi app đã chạy.
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
           let url = userActivity.webpageURL {
            (UIApplication.shared.delegate as? AppDelegate)?.handleUniversalLink(url)
        }
    }

    // MARK: - Vòng đời UI

    func sceneDidBecomeActive(_ scene: UIScene) {
        // TODO: scene ra foreground
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // TODO: sắp inactive (có cuộc gọi, mở Control Center)
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // TODO: scene vào background — lưu state
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // TODO: scene sắp ra foreground
    }
}
