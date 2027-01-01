import UIKit
import UserNotifications

/// AppDelegate — "bộ não toàn app". Sống suốt vòng đời process, KHÔNG dựng UI.
///
/// Đây là bộ khung đầy đủ: mọi handler (Firebase, push APNs, deep link, lifecycle)
/// đã có sẵn hàm trống + TODO. Cắm logic thật vào từng hàm khi cần — base đủ dùng.
@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    // MARK: - Launch

    /// Gọi 1 lần sau khởi động, TRƯỚC khi scene tạo. Nơi khởi tạo service toàn cục.
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        configureFirebase()
        setupPushNotification(application)

        #if DEBUG
        // Verify nhanh: nib XIB load được (File's Owner + outlet đúng). Sai wiring → crash tại đây.
        _ = DemoHomeViewController(nibName: "DemoHomeViewController", bundle: nil).view
        _ = DemoPushViewController()
        _ = DemoPresentViewController(nibName: "DemoPresentViewController", bundle: nil).view
        _ = TodoListViewController(nibName: "TodoListViewController", bundle: nil).view
        print("[XIB] Home/Push/Present/TodoList load OK")
        #endif

        return true
    }

    /// iOS 13+: mô tả cấu hình Scene → SceneDelegate nào phụ trách.
    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    // MARK: - Firebase

    /// TODO: cấu hình Firebase toàn cục.
    private func configureFirebase() {
        // FirebaseApp.configure()
        // RemoteConfigManager.configure()
        // Sentry / Crashlytics start...
    }

    // MARK: - Push notification (APNs)

    /// Đăng ký nhận push: set delegate, xin quyền, register remote.
    func setupPushNotification(_ application: UIApplication) {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error { print("[Push] requestAuthorization error:", error) }
            guard granted else { return }
            DispatchQueue.main.async { application.registerForRemoteNotifications() }
        }
    }

    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        print("[Push] APNs token:", token)
        // TODO: gửi token lên server / subscribe topic
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("[Push] register failed:", error)
    }

    /// Silent / background push (content-available). Báo fetch hoàn tất qua completionHandler.
    func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: [AnyHashable: Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        // TODO: xử lý dữ liệu silent push
        completionHandler(.newData)
    }

    // MARK: - UNUserNotificationCenterDelegate

    /// App đang foreground vẫn muốn hiện banner/sound/badge.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }

    /// User tap vào notification → điều hướng tới màn tương ứng.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        print("[Push] tapped:", userInfo)
        // TODO: đọc userInfo (type/id) → route tới màn hình (chat, process, ...)
        completionHandler()
    }

    // MARK: - Deep link / Universal link

    /// Mở app qua custom scheme (vd `myapp://...`) hoặc universal link khi app đã chạy.
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        return handleDeepLink(url)
    }

    /// Universal link / NSUserActivity (khi app đang chạy).
    func application(_ application: UIApplication,
                     continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
           let url = userActivity.webpageURL {
            return handleUniversalLink(url)
        }
        return false
    }

    /// Xử lý custom scheme / deeplink. TODO: route theo host/path.
    @discardableResult
    func handleDeepLink(_ url: URL) -> Bool {
        print("[Deeplink]", url)
        // TODO: switch url.host / url.path → mở màn tương ứng
        return true
    }

    /// Xử lý universal link. TODO: route theo url.path.
    @discardableResult
    func handleUniversalLink(_ url: URL) -> Bool {
        print("[UniversalLink]", url)
        return true
    }

    // MARK: - App lifecycle

    func applicationDidBecomeActive(_ application: UIApplication) {
        // TODO: app ra foreground — reconnect socket, refresh token, clear cache 24h...
    }

    func applicationWillResignActive(_ application: UIApplication) {
        // TODO: sắp inactive (mở Control Center...)
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // TODO: lưu state, tạm dừng timer/socket
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // TODO: reload tab, check passcode...
    }

    func applicationWillTerminate(_ application: UIApplication) {
        // TODO: flush log (Sentry), cleanup tài nguyên
    }
}
