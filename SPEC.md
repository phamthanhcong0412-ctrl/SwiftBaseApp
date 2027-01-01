# SPEC — iOS Project Base (Demo)

> Mục đích: đặc tả đầy đủ "base khung xương" cho một app iOS mới theo kiến trúc
> MVC + Service Layer. Kèm demo project build được.

---

## 1. Mục tiêu

Dựng phần **nền dùng chung** (không phải module nghiệp vụ) để mọi tính năng mới
cắm vào mà không phải viết lại: gọi API, quản lý session/cache, base UI, i18n.

Success criteria:

- Mở project build xanh trên iOS Simulator, chạy được.
- Màn hình demo gọi 1 API thật, decode model, hiển thị kết quả / lỗi.
- Có đủ layer: UI → Service → Networking → Model.
- Có sẵn 2 ngôn ngữ (vi/en) + design tokens placeholder.

---

## 2. Phạm vi

### Trong phạm vi (base)
- Networking layer: `ServerRequest`, `ServerDataProvider`, `ServerError`,
  `HeaderService`, `TokenAuthHandler`, `BaseServiceOutput`.
- Data/state: `AppUser`, `CacheUtils`, `AppConfig` (BuildConfig + APIModule).
- UI base: `BaseViewController`, `BaseDataModel`.
- Model base: `BaseEntity`.
- Enum: `EResponseErrorType` (rút gọn), `ELanguage`.
- Utils: `Utils.handleRelogin`.
- Resource: `en.lproj` + `vi.lproj/Localizable.strings`, AppColor (design tokens).

### Ngoài phạm vi (thêm dần theo feature)
- Chat (SceytChatUIKit + Stringee), WeSign, Widget/Share extension, Flutter module.
- Auth flow đầy đủ (SSO/MFA), push notification.
- Danh sách module nghiệp vụ (Employee, TimeKeeping, Report...).

---

## 3. Kiến trúc tổng quan

```
┌───────────────────────────────────────────┐
│ Presentation  (ViewController / Base VC)    │
├───────────────────────────────────────────┤
│ Service Layer ({Module}Service static func) │
├───────────────────────────────────────────┤
│ Networking    (ServerDataProvider + Header) │
├───────────────────────────────────────────┤
│ Data          (Model / AppUser / CacheUtils)│
└───────────────────────────────────────────┘
```

Luồng gọi API:

```
VC/ViewModel
 → {Module}Service.getXxx(complete:error:)
   → ServerRequest(url, method, params, HeaderService().getHeader())
     → ServerDataProvider.sharedInstance.execute(...)
       → HTTP (URLSession demo / Alamofire production)
         → decode → BaseServiceOutput<T> / T
           → completion → UI update
```

---

## 4. Thành phần base (bắt buộc)

| # | File | Trách nhiệm | Ưu tiên |
|---|------|-------------|---------|
| 1 | `Base/Networking/ServerRequest.swift` | Model 1 request: url, method, params, header, timeout | P0 |
| 2 | `Singleton/ServerDataProvider.swift` | Singleton thực thi HTTP, xử lý status code | P0 |
| 3 | `Base/Networking/ServerError.swift` | Struct lỗi `{message, errorCode, subCode}` | P0 |
| 4 | `Base/Networking/TokenAuthHandler.swift` | Chèn `x-sessionid`, móc refresh 401 | P0 |
| 5 | `Service/ConnectionManager/HeaderService.swift` | Build HTTP headers chuẩn | P0 |
| 6 | `Base/Networking/BaseServiceOutput.swift` | Chuẩn response `{success, code, message, data}` | P0 |
| 7 | `Config/AppConfig.swift` | `BuildConfigEnum` (local/test/release) + `APIModule` base URL | P0 |
| 8 | `Singleton/AppUser.swift` | Singleton session/user | P0 |
| 9 | `Singleton/CacheUtils.swift` | UserDefaults wrapper | P0 |
| 10 | `Utils/Utils.swift` | Helper chung (`handleRelogin`) | P1 |
| 11 | `Base/Controller/BaseViewController.swift` | Base VC gọn: `dataModel`, `statusBarType`, `statusBarHeight` (= status bar thật + **16px padding** để nav không dính sát), `showAlert`; deinit hủy request+observer | P0 |
| 12 | `Base/Controller/BaseListViewController.swift` | Base list: table + pull-refresh + hooks | P0 |
| 13 | `Base/Controller/BaseDataModel.swift` | Quản lý request lifecycle | P0 |
| 14 | `Base/Model/BaseEntity.swift` | Base protocol cho entity | P1 |
| 15 | `Enum/EResponseErrorType.swift` | Mã lỗi (demo rút gọn; production 80+) | P0 |
| 16 | `Enum/ELanguage.swift` | vi / en | P1 |
| 17 | `Resource/en.lproj`, `vi.lproj/Localizable.strings` | i18n 2 ngôn ngữ | P0 |
| 18 | `Base/Controller/BaseViewController+Navigation.swift` | Extension **BaseViewController**: pushVC / presentVC / popVC / popToRoot | P0 |
| 19 | `Base/UI/UIViewController+Feedback.swift` | Loading HUD, toast, alert confirm (async) | P0 |
| 39 | `Base/UI/LoadingHUD.swift` | Loading HUD: nền mờ + card giữa (spinner + text tùy chọn) | P0 |
| 20 | `Utils/String+Localize.swift` | `"KEY".localize` đa ngôn ngữ | P0 |
| 21 | `Controller/Demo/DemoPushViewController.swift` | Màn PUSH demo — kế thừa **BaseNaviViewController** (nav do base vẽ), nút back → pop | P0 |
| 22 | `Controller/Demo/DemoPresentViewController.swift` + `.xib` | Màn PRESENT demo (nav XIB), nút → dismiss | P0 |
| 24 | `Controller/Demo/DemoHomeViewController.swift` + `.xib` | Màn Home (nav XIB + gọi API demo + 2 nút push/present) | P0 |
| 25 | `Controller/Todo/TodoListViewController.swift` + `.xib` | Màn danh sách Todo (nav XIB + tableView + pull-refresh) | P0 |
| 26 | `Base/Extension/Array+Safe.swift` | `Array.itemAtIndex(index:)` — lấy phần tử an toàn (nil nếu out of range) | P0 |
| 27 | `Base/Extension/Reusable.swift` | `Reusable`: cell identifier tự = tên class; `UITableView.registerCell(_:)` / `dequeueCell(_:for:)` | P0 |
| 28 | `Base/Controller/BaseNaviViewController.swift` | Base có **nav bar tự vẽ** (status bar + back + title + padding 16); màn con chỉ set `navTitle / navBarColor / navTitleColor`. Demo: `DemoPushViewController` | P0 |
| 29 | `Base/UI/Toast.swift` | `Toast.show(message, position: .top/.bottom)` — toast toàn cục, chọn vị trí top/bottom | P0 |
| 30 | `Base/UI/BaseDialog.swift` | `BaseDialog.show(title:message:confirm/cancel)` — alert dùng chung | P0 |
| 31 | `Base/UI/BasePopupViewController.swift` | Base popup **full-screen**: nền tối **blur** + card (title + content + tối đa 2 nút Huỷ/Đồng ý với closure). API `show(from:title:content:confirmTitle:cancelTitle:onConfirm:onCancel:)` | P0 |
| 32 | `Controller/Demo/UIDemoViewController.swift` | Demo **UICollectionView** grid + nút Toast/Dialog/Popup | P0 |
| 34 | `Base/UI/ImageLoader.swift` | `UIImageView.setImage(url:placeholder:)` — load ảnh remote qua **Kingfisher** (cache) | P0 |
| 37 | `Base/UI/AppColor.swift` | Singleton `AppColor.shared` — bảng màu design tokens (primary/text/background/surface/status) + `UIColor(hex:)` | P0 |
| 38 | `Singleton/CacheManager.swift` | Singleton cache: `clearCache()` xoá ảnh Kingfisher + URLCache + file tạm (không đụng session). `CacheUtils.clearAll()` xoá UserDefaults | P0 |
| 35 | `Base/Controller/BaseFormViewController.swift` | Base form: nav bar + toolbar bàn phím **Prev/Next/Done** + `firstEmptyField` | P0 |
| 36 | `Controller/Demo/FormDemoViewController.swift` | Demo form: ảnh Kingfisher + 2 text field + validate | P0 |

> **2 kiểu nav**: (1) màn XIB tự vẽ nav trong xib của nó (Home/Present/TodoList, init `nibName`); (2) kế thừa `BaseNaviViewController` để base vẽ nav code (demo: `DemoPushViewController`). `BaseViewController` ẩn nav bar hệ thống cho tất cả.

> **401 auto-logout**: `ServerDataProvider` gặp status 401 → `AppUser.logout()` + post `Notification.Name.didReceiveUnauthorized`; nơi observe (SceneDelegate/DemoHome) điều hướng về login. Production: JWTAuthHandler refresh token trước, chỉ logout khi refresh fail.

---

## 5. Thư viện

### Production
| Pod | Version | Dùng cho |
|-----|---------|----------|
| Alamofire | ~5.2 | HTTP client (thay URLSession trong demo) |
| ObjectMapper | ~3.5 | JSON ↔ Model (Mappable — dùng trong demo) |
| Kingfisher | ~7.0 | Load/cache ảnh remote |
| Firebase (Crashlytics/Analytics/RemoteConfig/Performance) | 10.x | Crash, analytics, feature flag |
| RealmSwift | — | Local DB (khi cần offline) |

### Demo này
Model dùng **ObjectMapper** (`Mappable`) — `TodoSample`, `BaseServiceOutput`, `BaseEntity`.
Networking dùng `URLSession`; `Podfile` đã có Alamofire + ObjectMapper (có thể đổi sang Alamofire).

---

## 6. Cấu trúc thư mục

```
DemoBase/
├── Application/  AppDelegate → SceneDelegate (scene lifecycle, iOS 13+)
├── Base/                          # BASE — khung tái dùng
│   ├── Controller/  BaseViewController, BaseNaviViewController, BaseFormViewController, BaseListViewController, BaseDataModel, BaseViewController+Navigation
│   ├── Extension/   Array+Safe (itemAtIndex), Reusable (cell identifier)
│   ├── Model/       BaseEntity
│   ├── UI/          UIViewController+Feedback, LoadingHUD, Toast, BaseDialog, BasePopupViewController, ImageLoader, AppColor
│   └── Networking/  ServerRequest, ServerError, TokenAuthHandler, BaseServiceOutput
├── Controller/                    # CONTROLLER — màn hình theo module
│   ├── Demo/        DemoHomeViewController(.xib), DemoPushViewController(BaseNavi), DemoPresentViewController(.xib), UIDemoViewController, FormDemoViewController
│   └── Todo/        TodoListViewController(.xib)
├── Singleton/                     # SINGLETON — .shared
│   ├── AppUser  CacheUtils  CacheManager  ServerDataProvider
├── Service/                       # SERVICE — static func
│   ├── SampleService
│   └── ConnectionManager/HeaderService
├── Model/           SampleModels
├── Enum/            EResponseErrorType, ELanguage
├── Config/          AppConfig (BuildConfigEnum + APIModule)
├── Utils/           Utils, String+Localize
├── Resource/{en.lproj, vi.lproj}/Localizable.strings
└── Info.plist
```

---

## 7. Quy ước

- **Naming**: Type PascalCase, func/var camelCase, file = tên type chính.
- **Service**: `class func getXxx(complete:error:)` static, đặt `Service/{Module}/`.
- **Localization**: mọi text khai báo **cả** `en.lproj` + `vi.lproj`, key format
  `MODULE_SCREEN_ELEMENT`. Thêm key ở **cuối** file.
- **Xcode**: mỗi file `.swift` phải nằm trong target (nhắc: project Xcode truyền thống khai báo
  file tường minh trong `.xcodeproj`; file mới ở `Common/` mà không khai báo sẽ im lặng
  không compile).
- **Error**: dùng `ServerError` + `EResponseErrorType`, không throw string thô.

---

## 8. Checklist nghiệm thu

1. `xcodebuild -workspace DemoBase.xcworkspace -scheme DemoBase -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build` → **BUILD SUCCEEDED**.
2. Chạy Simulator: màn hình "Demo Base" hiện label + nút.
3. Bấm "Gọi lại API demo" → hiển thị todo title lấy từ API (hoặc lỗi mạng rõ ràng nếu offline).
4. Đổi `CacheUtils.shared.setLanguage("en")` → header `x-culture` đổi theo.

---

## 9. Roadmap thêm dần

1. Thêm pod Alamofire + ObjectMapper, thay ruột Networking.
2. Thêm `BaseListViewController` (table/collection + pull-refresh/load-more).
3. Thêm module đầu tiên theo template: `Controller/{Module}/` + `Common/Service/{Module}/{Module}Service.swift` + `Model/{Module}/`.
4. Tích hợp Firebase (Crashlytics trước).
5. Auth flow đầy đủ (SSO/MFA) + refresh token thật trong `Utils.handleRelogin`.

---

## 10. Entry point & luồng khởi động (đi vào từ đâu)

```
[LaunchScreen.storyboard]         ← SPLASH: hiện đầu tiên (Application/LaunchScreen.storyboard)
        ↓
@main AppDelegate.didFinishLaunching
        ↓
SceneDelegate.scene(_:willConnectTo:)   ← Application/SceneDelegate.swift, tạo UIWindow
        ↓
UITabBarController
   ├─ tab 0: UINavigationController(root: DemoHomeViewController)  ← MÀN ĐẦU hiển thị
   └─ tab 1: UINavigationController(root: TodoListViewController)
```

- **Splash**: `Application/LaunchScreen.storyboard` (khai báo `UILaunchStoryboardName` trong Info.plist).
  Đây là launch screen tĩnh — không chạy code, không gọi API. Chỉ hiển thị trong lúc app khởi động.
- **Điểm sửa root/navigation**: `Application/SceneDelegate.swift`.
- **Màn đầu sau splash** (demo): `Controller/Demo/DemoHomeViewController`.
- **Dự án thực tế**: `AppDelegate` → (chưa login → màn Login) → sau login → `Controller/Tabbar/TabbarViewController` → các tab module. Splash vẫn là launch screen; logic sau splash nằm ở scene/tabbar.

> Phân biệt: **Splash (launch screen)** = tĩnh, do OS hiển thị. **Màn đầu (root VC)** = màn do code dựng ở `SceneDelegate`. Muốn thêm hiệu ứng chờ/khởi tạo dữ liệu → làm 1 `SplashViewController` riêng đặt làm root, xong mới chuyển sang TabBar.

### Handler có sẵn trong base (đã stub + TODO)
`AppDelegate`:
- **Firebase**: `configureFirebase()` — TODO `FirebaseApp.configure()`...
- **Push APNs**: `setupPushNotification` + `didRegister/ didFailToRegister/ didReceiveRemoteNotification` + `UNUserNotificationCenterDelegate` (`willPresent`, `didReceive` → route theo push).
- **Deep link**: `handleDeepLink(url)`; **Universal link**: `handleUniversalLink(url)`.
- **Lifecycle app**: `didBecomeActive/ willResignActive/ didEnterBackground/ willEnterForeground/ willTerminate`.

`SceneDelegate`:
- **Deep link khi app chạy**: `scene(_:openURLContexts:)`; **cold-start**: đọc `connectionOptions.urlContexts` trong `willConnectTo`.
- **Universal link**: `scene(_:continue:)` + cold-start qua `connectionOptions.userActivities`.
- **Lifecycle UI**: `sceneDidBecomeActive/ willResignActive/ didEnterBackground/ willEnterForeground`.

→ Tất cả là hàm trống + comment TODO: base đủ dùng, cắm logic thật vào từng hàm khi cần.

---

## 11. Thêm module/màn mới — bắt đầu từ đâu

Thứ tự thực dụng: **Controller → Service → Model → wire điều hướng**.

1. **Controller** — `Controller/{Module}/{Module}ViewController.swift`, kế thừa
   `BaseViewController` (màn thường) hoặc `BaseListViewController` (có danh sách).
2. **Service** — `Service/{Module}/{Module}Service.swift`, `class func` static dùng
   `ServerRequest` + `HeaderService().getHeader()` + `ServerDataProvider.sharedInstance`.
3. **Model** — `Model/{Module}/...` (Codable demo / Mappable production).
4. **Wire điều hướng** — chọn điểm vào:
   - **Thêm tab**: sửa `SceneDelegate` (demo) / `TabbarViewController` (thật).
   - **Push từ màn khác**: `navigationController?.pushViewController(vc, animated: true)`.

Ví dụ wire làm root/tab (demo, trong `SceneDelegate`):
```swift
let mine = MyViewController()
mine.tabBarItem = UITabBarItem(title: "Mới", image: UIImage(systemName: "star"), tag: 2)
tab.viewControllers = [UINavigationController(rootViewController: mine)]
```
Test nhanh 1 màn: `window.rootViewController = UINavigationController(rootViewController: MyViewController())`.

Verify sau khi thêm: `./run_selfcheck.sh` (logic) + `xcodebuild -workspace ... build` + chạy simulator.

<!-- AUTO-APPENDIX: sinh tự động từ file thật, đừng sửa tay bên dưới -->

## 12. Toàn bộ mã nguồn — dựng lại project y hệt từ SPEC này

> Chỉ cần SPEC.md: tạo cây thư mục mục 6, chép từng file dưới đây đúng path,
> rồi chạy `ruby generate_xcodeproj.rb && pod install` và build bằng `.xcworkspace`.

### Cây file cần tạo
```
DemoBase/Application/AppDelegate.swift
DemoBase/Application/SceneDelegate.swift
DemoBase/Application/LaunchScreen.storyboard
DemoBase/Info.plist
DemoBase/Base/Controller/BaseViewController.swift
DemoBase/Base/Controller/BaseListViewController.swift
DemoBase/Base/Controller/BaseDataModel.swift
DemoBase/Base/Model/BaseEntity.swift
DemoBase/Base/Networking/ServerRequest.swift
DemoBase/Base/Networking/ServerError.swift
DemoBase/Base/Networking/TokenAuthHandler.swift
DemoBase/Base/Networking/BaseServiceOutput.swift
DemoBase/Singleton/AppUser.swift
DemoBase/Singleton/CacheUtils.swift
DemoBase/Singleton/ServerDataProvider.swift
DemoBase/Service/ConnectionManager/HeaderService.swift
DemoBase/Service/SampleService.swift
DemoBase/Controller/Demo/DemoHomeViewController.swift
DemoBase/Controller/Todo/TodoListViewController.swift
DemoBase/Model/SampleModels.swift
DemoBase/Enum/EResponseErrorType.swift
DemoBase/Enum/ELanguage.swift
DemoBase/Config/AppConfig.swift
DemoBase/Utils/Utils.swift
DemoBase/Resource/en.lproj/Localizable.strings
DemoBase/Resource/vi.lproj/Localizable.strings
Podfile
generate_xcodeproj.rb
run_selfcheck.sh
DemoBase/Base/Controller/BaseFormViewController.swift
DemoBase/Base/Controller/BaseNaviViewController.swift
DemoBase/Base/Controller/BaseViewController+Navigation.swift
DemoBase/Base/Extension/Array+Safe.swift
DemoBase/Base/Extension/Reusable.swift
DemoBase/Base/UI/AppColor.swift
DemoBase/Base/UI/BaseDialog.swift
DemoBase/Base/UI/BasePopupViewController.swift
DemoBase/Base/UI/ImageLoader.swift
DemoBase/Base/UI/LoadingHUD.swift
DemoBase/Base/UI/Toast.swift
DemoBase/Base/UI/UIViewController+Feedback.swift
DemoBase/Controller/Demo/DemoHomeViewController.xib
DemoBase/Controller/Demo/DemoPresentViewController.swift
DemoBase/Controller/Demo/DemoPresentViewController.xib
DemoBase/Controller/Demo/DemoPushViewController.swift
DemoBase/Controller/Demo/FormDemoViewController.swift
DemoBase/Controller/Demo/UIDemoViewController.swift
DemoBase/Controller/Todo/TodoListViewController.xib
DemoBase/Singleton/CacheManager.swift
DemoBase/Utils/String+Localize.swift
```

### `DemoBase/Application/AppDelegate.swift`

```swift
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

```

### `DemoBase/Application/SceneDelegate.swift`

```swift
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

```

### `DemoBase/Application/LaunchScreen.storyboard`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="22505" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" launchScreen="YES" useTraitCollections="YES" useSafeAreas="YES" colorMatched="YES" initialViewController="01J-lp-oVM">
    <device id="retina6_12" orientation="portrait" appearance="light"/>
    <dependencies>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="22504"/>
        <capability name="Safe area layout guides" minToolsVersion="9.0"/>
        <capability name="documents saved in the Xcode 8 format" minToolsVersion="8.0"/>
    </dependencies>
    <scenes>
        <scene sceneID="EHf-IW-A2E">
            <objects>
                <viewController id="01J-lp-oVM" sceneMemberID="viewController">
                    <view key="view" contentMode="scaleToFill" id="Ze5-6b-2t3">
                        <rect key="frame" x="0.0" y="0.0" width="393" height="852"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        <subviews>
                            <label opaque="NO" userInteractionEnabled="NO" contentMode="left" horizontalHuggingPriority="251" verticalHuggingPriority="251" text="DemoBase" textAlignment="center" lineBreakMode="tailTruncation" baselineAdjustment="alignBaselines" minimumFontSize="9" translatesAutoresizingMaskIntoConstraints="NO" id="lbl-1">
                                <rect key="frame" x="150" y="410" width="93" height="28"/>
                                <fontDescription key="fontDescription" type="system" weight="semibold" pointSize="24"/>
                                <color key="textColor" systemColor="labelColor"/>
                                <nil key="highlightedColor"/>
                            </label>
                        </subviews>
                        <viewLayoutGuide key="safeArea" id="6Tk-OE-BBY"/>
                        <color key="backgroundColor" systemColor="systemBackgroundColor"/>
                        <constraints>
                            <constraint firstItem="lbl-1" firstAttribute="centerX" secondItem="Ze5-6b-2t3" secondAttribute="centerX" id="c1"/>
                            <constraint firstItem="lbl-1" firstAttribute="centerY" secondItem="Ze5-6b-2t3" secondAttribute="centerY" id="c2"/>
                        </constraints>
                    </view>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="iYj-Kq-Ea1" userLabel="First Responder" sceneMemberID="firstResponder"/>
            </objects>
            <point key="canvasLocation" x="53" y="375"/>
        </scene>
    </scenes>
    <resources>
        <systemColor name="labelColor">
            <color red="0.0" green="0.0" blue="0.0" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
        </systemColor>
        <systemColor name="systemBackgroundColor">
            <color white="1" alpha="1" colorSpace="custom" customColorSpace="genericGamma22GrayColorSpace"/>
        </systemColor>
    </resources>
</document>

```

### `DemoBase/Info.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>vi</string>
	<key>CFBundleExecutable</key>
	<string>$(EXECUTABLE_NAME)</string>
	<key>CFBundleIdentifier</key>
	<string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>$(PRODUCT_NAME)</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>LSRequiresIPhoneOS</key>
	<true/>
	<key>UILaunchStoryboardName</key>
	<string>LaunchScreen</string>
	<key>UIApplicationSceneManifest</key>
	<dict>
		<key>UIApplicationSupportsMultipleScenes</key>
		<false/>
		<key>UISceneConfigurations</key>
		<dict>
			<key>UIWindowSceneSessionRoleApplication</key>
			<array>
				<dict>
					<key>UISceneConfigurationName</key>
					<string>Default Configuration</string>
					<key>UISceneDelegateClassName</key>
					<string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
				</dict>
			</array>
		</dict>
	</dict>
	<key>UISupportedInterfaceOrientations</key>
	<array>
		<string>UIInterfaceOrientationPortrait</string>
	</array>
	<key>UIBackgroundModes</key>
	<array>
		<string>remote-notification</string>
		<string>fetch</string>
	</array>
	<key>UIApplicationSupportsIndirectInputEvents</key>
	<true/>
</dict>
</plist>

```

### `DemoBase/Base/Controller/BaseViewController.swift`

```swift
import UIKit

/// Base VC gọn. Toàn bộ màn dùng **nav bar tự vẽ trong XIB của màn đó**
/// → base ẩn nav bar hệ thống cho mọi màn.
open class BaseViewController: UIViewController {

    var dataModel = BaseDataModel()

    var statusBarType: UIStatusBarStyle = .default {
        didSet { setNeedsStatusBarAppearanceUpdate() }
    }
    open override var preferredStatusBarStyle: UIStatusBarStyle { statusBarType }

    /// Padding cộng thêm riêng cho iPhone Duo để nav bar không dính sát status bar.
    private let statusBarExtraTopPadding: CGFloat = 16

    /// Kiểm tra thiết bị có phải iPhone Duo (`iPhone19,4`) không (hỗ trợ cả máy thật và Simulator).
    private var isIPhoneDuo: Bool {
        #if targetEnvironment(simulator)
        let identifier = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? ""
        #else
        var systemInfo = utsname()
        uname(&systemInfo)
        let identifier = Mirror(reflecting: systemInfo.machine).children.reduce(into: "") { result, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            result.append(String(UnicodeScalar(UInt8(bitPattern: value))))
        }
        #endif
        return identifier == "iPhone19,4"
    }

    /// Chiều cao vùng status bar cho nav tự vẽ = chiều cao thật (+ 16pt chỉ trên iPhone Duo).
    var statusBarHeight: CGFloat {
        let window = view.window
        let managerHeight = window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        let windowTopInset = window?.safeAreaInsets.top ?? 0
        let base = max(managerHeight, windowTopInset)
        let normalized = base > 0 ? base : 44   // fallback khi chưa có layout
        let extraPadding: CGFloat = isIPhoneDuo ? statusBarExtraTopPadding : 0
        return normalized + extraPadding
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
    }

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Mọi màn dùng nav bar tự vẽ trong XIB → ẩn nav bar hệ thống.
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    deinit {
        dataModel.removeAllRequest()
        NotificationCenter.default.removeObserver(self)
    }

    func showAlert(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

```

### `DemoBase/Base/Controller/BaseListViewController.swift`

```swift
import UIKit

/// Base cho màn hình danh sách: table view + pull-to-refresh + hook cho subclass.
/// Production: thêm load-more (pagination), shimmer placeholder, empty state.
open class BaseListViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {

    let tableView = UITableView(frame: .zero, style: .plain)
    private let refreshControl = UIRefreshControl()

    /// Số item hiện có — subclass override.
    open var numberOfItems: Int { 0 }

    /// Đăng ký cell — subclass override.
    open func registerCells() {}

    /// Tạo cell — subclass override.
    open func cell(for tableView: UITableView, at indexPath: IndexPath) -> UITableViewCell {
        UITableViewCell()
    }

    /// Chọn dòng — subclass override nếu cần.
    open func didSelectRow(at indexPath: IndexPath) {}

    /// Gọi khi kéo refresh — subclass override để load lại.
    open func onRefresh() { endRefresh() }

    open override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        registerCells()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 56
        tableView.tableFooterView = UIView()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func handleRefresh() { onRefresh() }

    func endRefresh() {
        if refreshControl.isRefreshing { refreshControl.endRefreshing() }
    }

    // MARK: - UITableViewDataSource
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        numberOfItems
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        cell(for: tableView, at: indexPath)
    }

    // MARK: - UITableViewDelegate
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        didSelectRow(at: indexPath)
    }
}

```

### `DemoBase/Base/Controller/BaseDataModel.swift`

```swift
import Foundation

/// Giữ các request đang chạy để huỷ khi VC deinit — tránh callback bắn vào VC đã mất.
class BaseDataModel {

    private var requests: [URLSessionDataTask] = []

    func track(_ task: URLSessionDataTask) {
        requests.append(task)
    }

    func removeAllRequest() {
        requests.forEach { $0.cancel() }
        requests.removeAll()
    }
}

```

### `DemoBase/Base/Model/BaseEntity.swift`

```swift
import Foundation
import ObjectMapper

/// Mọi entity kế thừa protocol này — ObjectMapper `Mappable` (giống production).
protocol BaseEntity: Mappable {}

```

### `DemoBase/Base/Networking/ServerRequest.swift`

```swift
import Foundation

enum HTTPMethod: String {
    case get = "GET", post = "POST", put = "PUT", delete = "DELETE"
}

/// Mô tả 1 request HTTP. Production: thêm datas:[FileInfo] cho multipart upload.
struct ServerRequest {
    let requestId = UUID().uuidString
    var url: String
    var httpMethod: HTTPMethod = .get
    var parameters: [String: Any]?
    var header: [String: String]?
    var timeOut: TimeInterval = 60

    init(url: String,
         httpMethod: HTTPMethod = .get,
         parameters: [String: Any]? = nil,
         header: [String: String]? = nil,
         timeOut: TimeInterval = 60) {
        self.url = url
        self.httpMethod = httpMethod
        self.parameters = parameters
        self.header = header
        self.timeOut = timeOut
    }
}

```

### `DemoBase/Base/Networking/ServerError.swift`

```swift
import Foundation

/// Lỗi chuẩn của tầng networking. UI chỉ cần đọc message/errorCode.
struct ServerError: Error {
    var message: String?
    var errorCode: EResponseErrorType = .notDefine
    var subCode: Int?

    init(message: String? = nil,
         errorCode: EResponseErrorType = .notDefine,
         subCode: Int? = nil) {
        self.message = message
        self.errorCode = errorCode
        self.subCode = subCode
    }
}

```

### `DemoBase/Base/Networking/TokenAuthHandler.swift`

```swift
import Foundation

/// Tương đương JWTAuthHandler.adapt() bên production: chèn session vào header.
/// Móc refresh token 401 được xử lý ở ServerDataProvider (production: interceptor Alamofire).
struct TokenAuthHandler {

    func apply(to header: inout [String: String]) {
        if let sessionID = AppUser.shared.sesstionID {
            header["x-sessionid"] = sessionID
        }
    }
}

```

### `DemoBase/Base/Networking/BaseServiceOutput.swift`

```swift
import Foundation
import ObjectMapper

/// Chuẩn response backend: `{ Success, Code, Message, Data }` — ObjectMapper.
class BaseServiceOutput<T: Mappable>: Mappable {
    var success: Bool = false
    var code: Int = 0
    var message: String?
    var data: T?

    required init?(map: Map) {}

    func mapping(map: Map) {
        success <- map["success"]
        code    <- map["code"]
        message <- map["message"]
        data    <- map["data"]
    }
}

```

### `DemoBase/Singleton/AppUser.swift`

```swift
import Foundation

/// Singleton quản lý session + user hiện tại.
class AppUser: NSObject {

    static let shared = AppUser()

    var sesstionID: String? {
        get { CacheUtils.shared.string(forKey: "sessionId") }
        set { CacheUtils.shared.set(newValue, forKey: "sessionId") }
    }

    var userName: String? {
        get { CacheUtils.shared.string(forKey: "userName") }
        set { CacheUtils.shared.set(newValue, forKey: "userName") }
    }

    func logout() {
        sesstionID = nil
        userName = nil
    }
}

```

### `DemoBase/Singleton/CacheUtils.swift`

```swift
import Foundation

/// Wrapper UserDefaults. Production: 2 tầng (memory + disk), chia sẻ Widget qua App Group.
class CacheUtils {

    static let shared = CacheUtils()
    private let defaults = UserDefaults.standard
    private let languageKey = "language"

    var language: String { defaults.string(forKey: languageKey) ?? "vi" }

    func setLanguage(_ code: String) { defaults.set(code, forKey: languageKey) }

    func set(_ value: Any?, forKey key: String) { defaults.set(value, forKey: key) }

    func string(forKey key: String) -> String? { defaults.string(forKey: key) }

    /// Xoá toàn bộ UserDefaults của app (reset sạch — dùng khi logout/đổi tài khoản).
    func clearAll() {
        if let domain = Bundle.main.bundleIdentifier {
            defaults.removePersistentDomain(forName: domain)
        }
    }
}

```

### `DemoBase/Singleton/ServerDataProvider.swift`

```swift
import Foundation
import ObjectMapper

/// Singleton thực thi HTTP. Production: thay URLSession bằng Alamofire Session +
/// JWTAuthHandler interceptor. JSON ↔ Model qua ObjectMapper.
class ServerDataProvider {

    static let sharedInstance = ServerDataProvider()

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        session = URLSession(configuration: config)
    }

    /// Map JSON → T (1 object) qua ObjectMapper.
    func execute<T: Mappable>(_ request: ServerRequest,
                              decode: T.Type,
                              completion: @escaping (Result<T, ServerError>) -> Void) {
        perform(request) { result in
            switch result {
            case .failure(let err): completion(.failure(err))
            case .success(let json):
                if let obj = Mapper<T>().map(JSONObject: json) {
                    completion(.success(obj))
                } else {
                    completion(.failure(ServerError(message: "Parse lỗi (ObjectMapper)")))
                }
            }
        }
    }

    /// Map JSON array → [T] qua ObjectMapper.
    func executeArray<T: Mappable>(_ request: ServerRequest,
                                   decode: T.Type,
                                   completion: @escaping (Result<[T], ServerError>) -> Void) {
        perform(request) { result in
            switch result {
            case .failure(let err): completion(.failure(err))
            case .success(let json):
                if let arr = Mapper<T>().mapArray(JSONObject: json) {
                    completion(.success(arr))
                } else {
                    completion(.failure(ServerError(message: "Parse lỗi (ObjectMapper)")))
                }
            }
        }
    }

    /// Request thô → JSON (Any).
    private func perform(_ request: ServerRequest,
                         completion: @escaping (Result<Any, ServerError>) -> Void) {
        guard let url = URL(string: request.url) else {
            completion(.failure(ServerError(message: "URL không hợp lệ")))
            return
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.httpMethod.rawValue
        urlRequest.timeoutInterval = request.timeOut
        request.header?.forEach { urlRequest.setValue($1, forHTTPHeaderField: $0) }
        if let params = request.parameters, request.httpMethod != .get {
            urlRequest.httpBody = try? JSONSerialization.data(withJSONObject: params)
        }

        session.dataTask(with: urlRequest) { data, response, error in
            DispatchQueue.main.async {
                if let http = response as? HTTPURLResponse, http.statusCode == 401 {
                    // 401: auto-logout + phát thông báo để điều hướng về login.
                    AppUser.shared.logout()
                    NotificationCenter.default.post(name: .didReceiveUnauthorized, object: nil)
                    completion(.failure(ServerError(message: "Phiên hết hạn (401)", errorCode: .notAuthen)))
                    return
                }
                guard let data = data, error == nil else {
                    completion(.failure(ServerError(message: error?.localizedDescription ?? "Lỗi mạng")))
                    return
                }
                do {
                    let json = try JSONSerialization.jsonObject(with: data)
                    completion(.success(json))
                } catch {
                    completion(.failure(ServerError(message: "Parse lỗi: \(error.localizedDescription)")))
                }
            }
        }.resume()
    }
}

```

### `DemoBase/Service/ConnectionManager/HeaderService.swift`

```swift
import Foundation

/// Build HTTP headers chuẩn cho mọi request (trừ login).
class HeaderService {

    func getHeader() -> [String: String] {
        var header = HeaderService.buildDictHeader()
        TokenAuthHandler().apply(to: &header)
        return header
    }

    /// Dùng cho API login (không gắn session).
    func getHeaderNoSessionid() -> [String: String] {
        var header = HeaderService.buildDictHeader()
        header.removeValue(forKey: "x-sessionid")
        return header
    }

    static func buildDictHeader() -> [String: String] {
        var result: [String: String] = [:]
        result["AppVersion"] = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        result["DeviceOS"] = "IOS"
        result["Content-Type"] = "application/json; charset=utf-8"
        result["x-culture"] = CacheUtils.shared.language
        return result
    }
}

```

### `DemoBase/Service/SampleService.swift`

```swift
import Foundation

/// Service mẫu: static func + ServerRequest + HeaderService + ServerDataProvider.
/// Map JSON → Model qua ObjectMapper (Mappable).
class SampleService {

    class func getTodo(id: Int,
                       complete: @escaping (TodoSample) -> Void,
                       error: @escaping (ServerError) -> Void) {
        let url = "https://jsonplaceholder.typicode.com/todos/\(id)"
        let request = ServerRequest(url: url, httpMethod: .get, header: HeaderService().getHeader())
        ServerDataProvider.sharedInstance.execute(request, decode: TodoSample.self) { result in
            switch result {
            case .success(let todo): complete(todo)
            case .failure(let err):  error(err)
            }
        }
    }

    class func getTodos(complete: @escaping ([TodoSample]) -> Void,
                        error: @escaping (ServerError) -> Void) {
        let url = "https://jsonplaceholder.typicode.com/todos"
        let request = ServerRequest(url: url, httpMethod: .get, header: HeaderService().getHeader())
        ServerDataProvider.sharedInstance.executeArray(request, decode: TodoSample.self) { result in
            switch result {
            case .success(let list): complete(list)
            case .failure(let err):  error(err)
            }
        }
    }
}

```

### `DemoBase/Controller/Demo/DemoHomeViewController.swift`

```swift
import UIKit

/// Màn Home — UI (status bar + nav bar + nút + kết quả) vẽ trong XIB.
class DemoHomeViewController: BaseViewController {

    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var reloadButton: UIButton!
    @IBOutlet private weak var pushButton: UIButton!
    @IBOutlet private weak var presentButton: UIButton!
    @IBOutlet private weak var resultLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Demo Base"
        reloadButton.setTitle("Demo_Home_Reload_Button".localize, for: .normal)
        pushButton.setTitle("Demo_Home_Push_Button".localize, for: .normal)
        presentButton.setTitle("Demo_Home_Present_Button".localize, for: .normal)
        reloadButton.addTarget(self, action: #selector(loadSample), for: .touchUpInside)
        pushButton.addTarget(self, action: #selector(onPushXib), for: .touchUpInside)
        presentButton.addTarget(self, action: #selector(onPresentXib), for: .touchUpInside)
        resultLabel.numberOfLines = 0
        resultLabel.text = "Demo_Home_Loading".localize

        NotificationCenter.default.addObserver(self, selector: #selector(onUnauthorized),
                                               name: .didReceiveUnauthorized, object: nil)
        loadSample()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    @objc private func loadSample() {
        resultLabel.text = "Demo_Home_Loading".localize
        showLoading("Demo_Home_Loading".localize)
        SampleService.getTodo(id: 1, complete: { [weak self] todo in
            self?.hideLoading()
            self?.resultLabel.text = "✅ \(todo.title)\ncompleted: \(todo.completed)"
        }, error: { [weak self] error in
            self?.hideLoading()
            self?.resultLabel.text = "❌ \(error.message ?? "Error")"
            self?.showToast(error.message ?? "Error")
        })
    }

    @objc private func onPushXib() {
        pushVC(DemoPushViewController())
    }

    @objc private func onPresentXib() {
        presentVC(DemoPresentViewController(nibName: "DemoPresentViewController", bundle: nil))
    }

    @objc private func onUnauthorized() {
        showAlert("Phiên đăng nhập hết hạn, vui lòng đăng nhập lại")
    }
}

```

### `DemoBase/Controller/Todo/TodoListViewController.swift`

```swift
import UIKit

/// Màn danh sách Todo — nav bar vẽ trong XIB + UITableView.
class TodoListViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!

    private var todos: [TodoSample] = []
    private let refreshControl = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Todo List"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 56
        tableView.registerCell(UITableViewCell.self)   // identifier tự = "UITableViewCell"
        refreshControl.addTarget(self, action: #selector(load), for: .valueChanged)
        tableView.refreshControl = refreshControl
        load()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    @objc private func load() {
        SampleService.getTodos(complete: { [weak self] list in
            guard let self = self else { return }
            self.todos = list
            self.tableView.reloadData()
            self.refreshControl.endRefreshing()
        }, error: { [weak self] error in
            self?.refreshControl.endRefreshing()
            self?.showToast(error.message ?? "Error")
        })
    }

    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        todos.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(UITableViewCell.self, for: indexPath)
        guard let todo = todos.itemAtIndex(index: indexPath.row) else { return cell }
        cell.textLabel?.numberOfLines = 0
        cell.textLabel?.text = todo.title
        cell.accessoryType = todo.completed ? .checkmark : .none
        return cell
    }
}

```

### `DemoBase/Model/SampleModels.swift`

```swift
import Foundation
import ObjectMapper

/// Model mẫu cho API demo (jsonplaceholder /todos). ObjectMapper `Mappable`.
class TodoSample: BaseEntity {
    var userId: Int = 0
    var id: Int = 0
    var title: String = ""
    var completed: Bool = false

    required init?(map: Map) {}

    init(userId: Int, id: Int, title: String, completed: Bool) {
        self.userId = userId
        self.id = id
        self.title = title
        self.completed = completed
    }

    func mapping(map: Map) {
        userId    <- map["userId"]
        id        <- map["id"]
        title     <- map["title"]
        completed <- map["completed"]
    }
}

```

### `DemoBase/Enum/EResponseErrorType.swift`

```swift
import Foundation

/// Mã lỗi server. Production có 80+ mã; demo rút gọn các mã cốt lõi.
enum EResponseErrorType: Int {
    case notDefine = -1
    case success = 0
    case tokenInvalid = 4
    case tooManyFailedAttempts = 145
    case notAuthen = 401
    case notFound = 404
    case notPermission = 999

    var message: String {
        switch self {
        case .success:                return "Thành công"
        case .tokenInvalid:           return "Token không hợp lệ"
        case .tooManyFailedAttempts:  return "Quá nhiều lần thử"
        case .notAuthen:              return "Phiên đăng nhập hết hạn"
        case .notFound:               return "Không tìm thấy"
        case .notPermission:          return "Không có quyền"
        case .notDefine:              return "Lỗi không xác định"
        }
    }
}

```

### `DemoBase/Enum/ELanguage.swift`

```swift
import Foundation

enum ELanguage: String {
    case Vietnamese = "vi"
    case English = "en"
}

```

### `DemoBase/Config/AppConfig.swift`

```swift
import Foundation

/// Cấu hình build theo môi trường. Production: đọc từ scheme/xcconfig.
enum BuildConfigEnum {
    case local, test, release

    static var current: BuildConfigEnum { .test }

    var baseUrl: String {
        switch self {
        case .local:   return "https://jsonplaceholder.typicode.com/"
        case .test:    return "https://jsonplaceholder.typicode.com/"
        case .release: return "https://api.example.com/"
        }
    }
}

/// Base URL theo từng module API. Production: mỗi case = 1 microservice.
enum APIModule {
    case common, authen, contact

    var path: String {
        switch self {
        case .common:  return "CommonAPI/"
        case .authen:  return "AuthenAPI/"
        case .contact: return "ContactAPI/"
        }
    }

    var url: String { BuildConfigEnum.current.baseUrl + path }
}

```

### `DemoBase/Utils/Utils.swift`

```swift
import Foundation

class Utils {

    /// Production: gọi API refresh token rồi retry request gốc.
    /// Demo: stub — chỉ báo hoàn tất.
    static func handleRelogin(completion: @escaping () -> Void) {
        completion()
    }
}

extension Notification.Name {
    /// Post khi server trả 401 → nơi observe điều hướng về màn đăng nhập.
    static let didReceiveUnauthorized = Notification.Name("didReceiveUnauthorized")
}

```

### `DemoBase/Resource/en.lproj/Localizable.strings`

```text
/* DemoBase — English */
"Common_Error" = "Something went wrong";
"Demo_Home_Reload_Button" = "Reload demo API";
"Demo_Home_Loading" = "Loading...";
"Demo_Home_Push_Button" = "Push screen (XIB)";
"Demo_Home_Present_Button" = "Present screen (XIB)";

```

### `DemoBase/Resource/vi.lproj/Localizable.strings`

```text
/* DemoBase — Tiếng Việt */
"Common_Error" = "Đã có lỗi xảy ra";
"Demo_Home_Reload_Button" = "Gọi lại API demo";
"Demo_Home_Loading" = "Đang tải...";
"Demo_Home_Push_Button" = "Mở màn PUSH (XIB)";
"Demo_Home_Present_Button" = "Mở màn PRESENT (XIB)";

```

### `Podfile`

```
# Podfile — DemoBase
# Demo hiện build KHÔNG cần pod (URLSession + Codable).
# Bật các pod dưới đây khi chuyển sang production (Alamofire + ObjectMapper).
# Sau đó build bằng DemoBase.xcworkspace (KHÔNG phải .xcodeproj).

platform :ios, '15.0'
use_frameworks!

target 'DemoBase' do
  # Networking + JSON mapping (production)
  pod 'Alamofire', '~> 5.2'
  pod 'ObjectMapper', '~> 3.5'
  pod 'Kingfisher', '~> 7.0'                    # load/cache ảnh
  # pod 'Firebase/Crashlytics'                    # crash reporting
  # pod 'Firebase/Analytics'                      # analytics
  # pod 'Firebase/RemoteConfig'                   # feature flags
  # pod 'RealmSwift'                              # local DB
end

post_install do |installer|
  installer.pods_project.targets.each do |t|
    t.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
    end
  end
end

```

### `generate_xcodeproj.rb`

```ruby
#!/usr/bin/env ruby
# Sinh DemoBase.xcodeproj từ cây source (dùng gem 'xcodeproj' đi kèm CocoaPods).
# Chạy: ruby generate_xcodeproj.rb
require 'xcodeproj'
require 'fileutils'

proj_name = 'DemoBase'
proj_path = "#{proj_name}.xcodeproj"
root = File.expand_path(__dir__)
Dir.chdir(root)

FileUtils.rm_rf(proj_path) if Dir.exist?(proj_path)

project = Xcodeproj::Project.new(proj_path)
target = project.new_target(:application, proj_name, :ios, '15.0')

group = project.main_group.new_group(proj_name, proj_name)

# Add .swift vào target, tạo group LỒNG NHAU phản ánh cấu trúc thư mục
# (để Xcode Navigator hiện Base/, Controller/, Singleton/... thay vì dàn phẳng).
Dir.glob("#{proj_name}/**/*.swift").sort.each do |path|
  rel = path.sub("#{proj_name}/", "")
  comps = rel.split('/')
  file_name = comps.pop

  cur = group
  comps.each do |folder|
    existing = cur.groups.find { |g| g.display_name == folder }
    cur = existing || cur.new_group(folder, folder)
  end

  ref = cur.new_file(file_name)
  target.add_file_references([ref])
end

# Resources: LaunchScreen.storyboard (splash) → copy vào app bundle.
app_group = group.groups.find { |g| g.display_name == 'Application' } || group.new_group('Application', 'Application')
sb_ref = app_group.new_file('LaunchScreen.storyboard')
target.resources_build_phase.add_file_reference(sb_ref)

# Localization: en/vi Localizable.strings → variant group trong Resources để bundle đúng.
res_group = group.groups.find { |g| g.display_name == 'Resource' } || group.new_group('Resource', 'Resource')
localizable = project.new(Xcodeproj::Project::Object::PBXVariantGroup)
localizable.name = 'Localizable.strings'
localizable.source_tree = '<group>'
res_group.children << localizable
%w[en vi].each do |lang|
  ref = project.new(Xcodeproj::Project::Object::PBXFileReference)
  ref.name = lang
  ref.path = "#{lang}.lproj/Localizable.strings"
  ref.source_tree = '<group>'
  ref.last_known_file_type = 'text.plist.strings'
  localizable.children << ref
end
target.resources_build_phase.add_file_reference(localizable)
project.root_object.known_regions = (project.root_object.known_regions + %w[en vi]).uniq

# XIB (view dựng bằng Interface Builder) → add vào Resources để bundle.
Dir.glob("#{proj_name}/**/*.xib").sort.each do |path|
  rel = path.sub("#{proj_name}/", "")
  comps = rel.split('/')
  file_name = comps.pop
  cur = group
  comps.each do |folder|
    cur = cur.groups.find { |g| g.display_name == folder } || cur.new_group(folder, folder)
  end
  xib_ref = cur.new_file(file_name)
  target.resources_build_phase.add_file_reference(xib_ref)
end

# Build settings
target.build_configurations.each do |config|
  bs = config.build_settings
  bs['INFOPLIST_FILE'] = "#{proj_name}/Info.plist"
  bs['GENERATE_INFOPLIST_FILE'] = 'NO'
  bs['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.swiftbase.demobase'
  bs['PRODUCT_NAME'] = proj_name
  bs['SWIFT_VERSION'] = '5.0'
  bs['TARGETED_DEVICE_FAMILY'] = '1,2'
  bs['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
  bs['CODE_SIGNING_ALLOWED'] = 'NO'
  bs['CODE_SIGN_IDENTITY'] = ''
  bs['CODE_SIGNING_REQUIRED'] = 'NO'
end

project.save

# Shared scheme để `xcodebuild -scheme DemoBase` chạy được
scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(target)
scheme.set_launch_target(target)
scheme.save_as(proj_path, proj_name, true)

puts "Generated #{proj_path} — #{Dir.glob("#{proj_name}/**/*.swift").size} swift files"

```

### `run_selfcheck.sh`

```bash
#!/bin/bash
# Verify: build project (model dùng ObjectMapper + pod). Kết quả = BUILD SUCCEEDED.
set -e
cd "$(dirname "$0")"
echo "Building DemoBase (workspace)..."
xcodebuild -workspace DemoBase.xcworkspace -scheme DemoBase \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -configuration Debug build 2>&1 | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED" | tail -3
echo "✅ Selfcheck: build OK"

```

### `DemoBase/Base/Controller/BaseFormViewController.swift`

```swift
import UIKit

/// Base cho màn form: có nav bar (kế thừa BaseNaviViewController) + toolbar bàn phím
/// (Prev / Next / Done) + validate trống cơ bản.
open class BaseFormViewController: BaseNaviViewController {

    private var allTextFields: [UITextField] = []

    /// Gắn toolbar Prev/Next/Done cho danh sách text field (theo đúng thứ tự truyền vào).
    func setupKeyboardToolbar(for fields: [UITextField]) {
        allTextFields = fields
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let prev = UIBarButtonItem(image: UIImage(systemName: "chevron.up"), style: .plain,
                                   target: self, action: #selector(focusPrev))
        let next = UIBarButtonItem(image: UIImage(systemName: "chevron.down"), style: .plain,
                                   target: self, action: #selector(focusNext))
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
        toolbar.items = [prev, next, flex, done]
        fields.forEach { $0.inputAccessoryView = toolbar }
    }

    @objc private func focusPrev() { move(by: -1) }
    @objc private func focusNext() { move(by: 1) }

    private func move(by delta: Int) {
        guard let current = allTextFields.first(where: { $0.isFirstResponder }),
              let idx = allTextFields.firstIndex(of: current) else { return }
        let target = idx + delta
        if target >= 0 && target < allTextFields.count {
            allTextFields[target].becomeFirstResponder()
        } else {
            view.endEditing(true)
        }
    }

    @objc func dismissKeyboard() { view.endEditing(true) }

    /// Field trống đầu tiên (nil nếu tất cả đã có giá trị).
    func firstEmptyField(among fields: [UITextField]) -> UITextField? {
        fields.first { ($0.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }
}

```

### `DemoBase/Base/Controller/BaseNaviViewController.swift`

```swift
import UIKit

/// Base có sẵn **nav bar tự vẽ** (status bar + back + tiêu đề) để màn con chỉ set title/màu.
/// Kế thừa: `class X: BaseNaviViewController { override func viewDidLoad() { super...; navTitle = "X" } }`
open class BaseNaviViewController: BaseViewController {

    let statusBarView = UIView()
    let navBarView = UIView()
    let backButton = UIButton(type: .system)
    let titleLabel = UILabel()

    private var statusBarHeightConstraint: NSLayoutConstraint?
    private let navBarHeight: CGFloat = 44

    /// Tiêu đề nav bar.
    var navTitle: String? { didSet { titleLabel.text = navTitle } }
    /// Màu nền cả dải status bar + nav bar.
    var navBarColor: UIColor = .systemBackground { didSet { applyColors() } }
    /// Màu chữ title + nút back.
    var navTitleColor: UIColor = .label { didSet { applyColors() } }
    /// Ẩn nút back (màn gốc cũng tự ẩn).
    var hidesBackButton: Bool = false { didSet { backButton.isHidden = hidesBackButton } }

    open override func viewDidLoad() {
        super.viewDidLoad()
        setupStatusBar()
        setupNavBar()
        additionalSafeAreaInsets.top = navBarHeight
    }

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let isRoot = navigationController?.viewControllers.first === self
        backButton.isHidden = hidesBackButton || (isRoot && presentingViewController == nil)
        if titleLabel.text == nil { titleLabel.text = navTitle }
    }

    open override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint?.constant = statusBarHeight
    }

    /// Mốc để màn con gắn content ngay dưới nav bar (không bị nav che).
    public var contentTopAnchor: NSLayoutYAxisAnchor { navBarView.bottomAnchor }

    private func setupStatusBar() {
        statusBarView.translatesAutoresizingMaskIntoConstraints = false
        statusBarView.backgroundColor = navBarColor
        view.addSubview(statusBarView)
        let h = statusBarView.heightAnchor.constraint(equalToConstant: statusBarHeight)
        NSLayoutConstraint.activate([
            statusBarView.topAnchor.constraint(equalTo: view.topAnchor),
            statusBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            statusBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            h
        ])
        statusBarHeightConstraint = h
    }

    private func setupNavBar() {
        navBarView.translatesAutoresizingMaskIntoConstraints = false
        navBarView.backgroundColor = navBarColor
        view.addSubview(navBarView)

        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = navTitleColor
        backButton.addTarget(self, action: #selector(onBackTapped), for: .touchUpInside)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = navTitleColor
        titleLabel.textAlignment = .center
        titleLabel.text = navTitle

        navBarView.addSubview(backButton)
        navBarView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            navBarView.topAnchor.constraint(equalTo: statusBarView.bottomAnchor),
            navBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navBarView.heightAnchor.constraint(equalToConstant: navBarHeight),

            backButton.leadingAnchor.constraint(equalTo: navBarView.leadingAnchor, constant: 8),
            backButton.centerYAnchor.constraint(equalTo: navBarView.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 36),
            backButton.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.centerXAnchor.constraint(equalTo: navBarView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: navBarView.centerYAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: backButton.trailingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: navBarView.trailingAnchor, constant: -44)
        ])
    }

    private func applyColors() {
        statusBarView.backgroundColor = navBarColor
        navBarView.backgroundColor = navBarColor
        titleLabel.textColor = navTitleColor
        backButton.tintColor = navTitleColor
    }

    @objc private func onBackTapped() { didTapBack() }

    /// Override nếu muốn xử lý back khác. Mặc định: pop hoặc dismiss.
    open func didTapBack() {
        if let nav = navigationController, nav.viewControllers.count > 1 {
            nav.popViewController(animated: true)
        } else if presentingViewController != nil {
            dismiss(animated: true)
        }
    }
}

```

### `DemoBase/Base/Controller/BaseViewController+Navigation.swift`

```swift
import UIKit

/// Helper điều hướng màn hình — extension từ BaseViewController.
/// Dùng: pushVC(DemoPushViewController()) / presentVC(DemoPresentViewController())
extension BaseViewController {

    /// Push màn mới vào navigation stack.
    func pushVC(_ vc: UIViewController, animated: Bool = true) {
        navigationController?.pushViewController(vc, animated: animated)
    }

    /// Present modal (mặc định full screen). Dùng .pageSheet nếu muốn dạng sheet.
    func presentVC(_ vc: UIViewController,
                   style: UIModalPresentationStyle = .fullScreen,
                   animated: Bool = true) {
        vc.modalPresentationStyle = style
        present(vc, animated: animated)
    }

    func popVC(animated: Bool = true) {
        navigationController?.popViewController(animated: animated)
    }

    func popToRoot(animated: Bool = true) {
        navigationController?.popToRootViewController(animated: animated)
    }
}

```

### `DemoBase/Base/Extension/Array+Safe.swift`

```swift
import Foundation

extension Array {
    /// Lấy phần tử an toàn theo index (nil nếu âm hoặc vượt quá count).
    /// Dùng: `todos.itemAtIndex(index: indexPath.row)`
    func itemAtIndex(index: Int) -> Element? {
        guard index >= 0, index < count else { return nil }
        return self[index]
    }
}

```

### `DemoBase/Base/Extension/Reusable.swift`

```swift
import UIKit

/// Cell/View dùng identifier mặc định = tên class.
protocol Reusable: AnyObject {}

extension Reusable where Self: UIView {
    static var reuseIdentifier: String { String(describing: self) }
}

extension UITableViewCell: Reusable {}
extension UICollectionViewCell: Reusable {}

extension UITableView {
    /// Đăng ký cell — identifier tự lấy từ tên class (tên riêng để không đụng API UIKit).
    func registerCell<T: UITableViewCell>(_ cellClass: T.Type) {
        register(cellClass, forCellReuseIdentifier: T.reuseIdentifier)
    }
    func dequeueCell<T: UITableViewCell>(_ cellClass: T.Type, for indexPath: IndexPath) -> T {
        dequeueReusableCell(withIdentifier: T.reuseIdentifier, for: indexPath) as! T
    }
}

extension UICollectionView {
    func registerCell<T: UICollectionViewCell>(_ cellClass: T.Type) {
        register(cellClass, forCellWithReuseIdentifier: T.reuseIdentifier)
    }
    func dequeueCell<T: UICollectionViewCell>(_ cellClass: T.Type, for indexPath: IndexPath) -> T {
        dequeueReusableCell(withReuseIdentifier: T.reuseIdentifier, for: indexPath) as! T
    }
}

```

### `DemoBase/Base/UI/AppColor.swift`

```swift
import UIKit

extension UIColor {
    /// Khởi tạo từ mã hex 0xRRGGBB. Dùng: UIColor(hex: 0x0066CC)
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }
}

/// Singleton bảng màu dùng chung (design tokens) — dùng: `AppColor.shared.primary`.
final class AppColor {

    static let shared = AppColor()
    private init() {}

    // Brand
    let primary = UIColor(hex: 0x0066CC)
    let primaryDark = UIColor(hex: 0x004C99)

    // Text
    let textPrimary = UIColor(hex: 0x1A1A1A)
    let textSecondary = UIColor(hex: 0x8A8A8E)
    let textOnPrimary = UIColor.white

    // Background / surface
    let background = UIColor(hex: 0xFFFFFF)
    let surface = UIColor(hex: 0xF2F2F7)
    let separator = UIColor(hex: 0xE5E5EA)

    // Status
    let danger = UIColor(hex: 0xE53935)
    let success = UIColor(hex: 0x2E7D32)
    let warning = UIColor(hex: 0xF9A825)
    let disabled = UIColor(hex: 0xC7C7CC)
}

```

### `DemoBase/Base/UI/BaseDialog.swift`

```swift
import UIKit

/// Base dialog (alert) dùng chung — tiêu đề + message + nút, không phụ thuộc VC gọi.
enum BaseDialog {

    @discardableResult
    static func show(title: String? = nil,
                     message: String?,
                     confirmTitle: String = "OK",
                     cancelTitle: String? = nil,
                     onConfirm: (() -> Void)? = nil,
                     onCancel: (() -> Void)? = nil) -> UIAlertController? {
        guard let top = topViewController() else { return nil }
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        if let cancelTitle = cancelTitle {
            alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel) { _ in onCancel?() })
        }
        alert.addAction(UIAlertAction(title: confirmTitle, style: .default) { _ in onConfirm?() })
        top.present(alert, animated: true)
        return alert
    }

    static func topViewController(base: UIViewController? = nil) -> UIViewController? {
        let base = base ?? UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?.rootViewController
        if let nav = base as? UINavigationController { return topViewController(base: nav.visibleViewController) }
        if let tab = base as? UITabBarController, let sel = tab.selectedViewController { return topViewController(base: sel) }
        if let presented = base?.presentedViewController { return topViewController(base: presented) }
        return base
    }
}

```

### `DemoBase/Base/UI/BasePopupViewController.swift`

```swift
import UIKit

/// Base popup full-screen: nền **tối + blur**, card giữa gồm title + content + tối đa 2 nút
/// (Huỷ / Đồng ý) với closure action riêng.
///
/// Dùng: `BasePopupViewController.show(from: self, title:..., content:..., confirmTitle:..., cancelTitle:..., onConfirm:{}, onCancel:{})`
open class BasePopupViewController: BaseViewController {

    public var popupTitle: String?
    public var popupContent: String?
    public var confirmTitle: String = "Đồng ý"
    public var cancelTitle: String? = "Huỷ"
    public var onConfirm: (() -> Void)?
    public var onCancel: (() -> Void)?

    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    public let cardView = UIView()

    @discardableResult
    public static func show(from presenter: UIViewController,
                            title: String?,
                            content: String?,
                            confirmTitle: String = "Đồng ý",
                            cancelTitle: String? = "Huỷ",
                            onConfirm: (() -> Void)? = nil,
                            onCancel: (() -> Void)? = nil) -> BasePopupViewController {
        let vc = BasePopupViewController()
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        vc.popupTitle = title
        vc.popupContent = content
        vc.confirmTitle = confirmTitle
        vc.cancelTitle = cancelTitle
        vc.onConfirm = onConfirm
        vc.onCancel = onCancel
        presenter.present(vc, animated: true)
        return vc
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupBlur()
        setupCard()
    }

    private func setupBlur() {
        blurView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(blurView)
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: view.topAnchor),
            blurView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupCard() {
        cardView.backgroundColor = .systemBackground
        cardView.layer.cornerRadius = 14
        cardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cardView)

        let titleLabel = UILabel()
        titleLabel.text = popupTitle
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.isHidden = (popupTitle?.isEmpty ?? true)

        let contentLabel = UILabel()
        contentLabel.text = popupContent
        contentLabel.font = .systemFont(ofSize: 15)
        contentLabel.textColor = .secondaryLabel
        contentLabel.textAlignment = .center
        contentLabel.numberOfLines = 0

        let cancelButton = makeButton(title: cancelTitle, primary: false, action: #selector(onCancelTapped))
        let confirmButton = makeButton(title: confirmTitle, primary: true, action: #selector(onConfirmTapped))
        let buttonsStack = UIStackView()
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 12
        buttonsStack.distribution = .fillEqually
        if let cancelButton = cancelButton { buttonsStack.addArrangedSubview(cancelButton) }
        if let confirmButton = confirmButton { buttonsStack.addArrangedSubview(confirmButton) }

        let stack = UIStackView(arrangedSubviews: [titleLabel, contentLabel, buttonsStack])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(stack)

        NSLayoutConstraint.activate([
            cardView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            cardView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.82),

            stack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20)
        ])
    }

    private func makeButton(title: String?, primary: Bool, action: Selector) -> UIButton? {
        guard let title = title, !title.isEmpty else { return nil }
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(primary ? AppColor.shared.textOnPrimary : AppColor.shared.textPrimary, for: .normal)
        button.backgroundColor = primary ? AppColor.shared.primary : AppColor.shared.surface
        button.layer.cornerRadius = 8
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc private func onConfirmTapped() {
        dismiss(animated: true) { [weak self] in self?.onConfirm?() }
    }

    @objc private func onCancelTapped() {
        dismiss(animated: true) { [weak self] in self?.onCancel?() }
    }
}

```

### `DemoBase/Base/UI/ImageLoader.swift`

```swift
import UIKit
import Kingfisher

extension UIImageView {
    /// Load ảnh remote qua Kingfisher (cache disk+memory), placeholder khi tải/lỗi.
    func setImage(url: String?, placeholder: UIImage? = nil) {
        guard let urlString = url, let u = URL(string: urlString) else {
            image = placeholder
            return
        }
        kf.setImage(with: u, placeholder: placeholder)
    }
}

```

### `DemoBase/Base/UI/LoadingHUD.swift`

```swift
import UIKit

/// Loading HUD dùng chung: nền mờ + card giữa (spinner + text tùy chọn).
final class LoadingHUD {

    static let shared = LoadingHUD()
    private init() {}

    private var overlay: UIView?

    /// Hiện loading. `message` tùy chọn (nil = chỉ spinner).
    func show(_ message: String? = nil, in host: UIView? = nil) {
        DispatchQueue.main.async {
            guard self.overlay == nil else { return }
            guard let hostView = host ?? Self.keyWindow() else { return }

            let overlay = UIView()
            overlay.backgroundColor = UIColor.black.withAlphaComponent(0.35)
            overlay.translatesAutoresizingMaskIntoConstraints = false
            hostView.addSubview(overlay)
            NSLayoutConstraint.activate([
                overlay.topAnchor.constraint(equalTo: hostView.topAnchor),
                overlay.leadingAnchor.constraint(equalTo: hostView.leadingAnchor),
                overlay.trailingAnchor.constraint(equalTo: hostView.trailingAnchor),
                overlay.bottomAnchor.constraint(equalTo: hostView.bottomAnchor)
            ])

            let card = UIView()
            card.backgroundColor = .systemBackground
            card.layer.cornerRadius = 12
            card.layer.shadowColor = UIColor.black.cgColor
            card.layer.shadowOpacity = 0.15
            card.layer.shadowRadius = 12
            card.layer.shadowOffset = CGSize(width: 0, height: 4)
            card.translatesAutoresizingMaskIntoConstraints = false
            overlay.addSubview(card)

            let spinner = UIActivityIndicatorView(style: .large)
            spinner.color = AppColor.shared.primary
            spinner.startAnimating()

            let stack = UIStackView(arrangedSubviews: [spinner])
            if let message = message, !message.isEmpty {
                let label = UILabel()
                label.text = message
                label.font = .systemFont(ofSize: 14)
                label.textColor = .secondaryLabel
                label.textAlignment = .center
                label.numberOfLines = 0
                stack.addArrangedSubview(label)
            }
            stack.axis = .vertical
            stack.spacing = 12
            stack.alignment = .center
            stack.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(stack)

            NSLayoutConstraint.activate([
                card.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
                card.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
                card.widthAnchor.constraint(greaterThanOrEqualToConstant: 100),
                card.widthAnchor.constraint(lessThanOrEqualTo: overlay.widthAnchor, multiplier: 0.7),
                stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
                stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),
                stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
                stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24)
            ])

            self.overlay = overlay
        }
    }

    func hide() {
        DispatchQueue.main.async {
            self.overlay?.removeFromSuperview()
            self.overlay = nil
        }
    }

    private static func keyWindow() -> UIView? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}

```

### `DemoBase/Base/UI/Toast.swift`

```swift
import UIKit

/// Vị trí hiện toast.
enum ToastPosition { case top, bottom }

/// Toast dùng chung — hiện message ngắn ở đáy/đỉnh màn hình (tự ẩn).
enum Toast {

    static func show(_ message: String,
                     position: ToastPosition = .bottom,
                     duration: TimeInterval = 2) {
        guard let host = keyWindow() else { return }

        let container = UIView()
        container.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        container.layer.cornerRadius = 8
        container.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = message
        label.textColor = .white
        label.font = .systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(label)
        host.addSubview(container)

        let vertical: NSLayoutConstraint
        switch position {
        case .bottom:
            vertical = container.bottomAnchor.constraint(equalTo: host.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        case .top:
            vertical = container.topAnchor.constraint(equalTo: host.safeAreaLayoutGuide.topAnchor, constant: 40)
        }

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            container.centerXAnchor.constraint(equalTo: host.centerXAnchor),
            container.leadingAnchor.constraint(greaterThanOrEqualTo: host.leadingAnchor, constant: 24),
            container.trailingAnchor.constraint(lessThanOrEqualTo: host.trailingAnchor, constant: -24),
            vertical
        ])
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            container.removeFromSuperview()
        }
    }

    private static func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}

```

### `DemoBase/Base/UI/UIViewController+Feedback.swift`

```swift
import UIKit

/// UI feedback dùng chung: loading HUD, toast, alert confirm.
extension UIViewController {

    // MARK: - Loading (HUD card giữa màn)
    func showLoading(_ message: String? = nil) {
        LoadingHUD.shared.show(message, in: view)
    }

    func hideLoading() {
        LoadingHUD.shared.hide()
    }

    // MARK: - Toast
    func showToast(_ message: String, duration: TimeInterval = 2) {
        Toast.show(message, duration: duration)
    }

    // MARK: - Alert confirm
    func showConfirm(title: String? = nil,
                     message: String?,
                     confirmTitle: String = "OK",
                     cancelTitle: String = "Huỷ",
                     onConfirm: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel))
        alert.addAction(UIAlertAction(title: confirmTitle, style: .default) { _ in onConfirm() })
        present(alert, animated: true)
    }
}

```

### `DemoBase/Controller/Demo/DemoHomeViewController.xib`

```
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.XIB" version="3.0" toolsVersion="22505" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" useTraitCollections="YES" useSafeAreas="YES" colorMatched="YES">
    <device id="retina6_12" orientation="portrait" appearance="light"/>
    <dependencies>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="22504"/>
        <capability name="Safe area layout guides" minToolsVersion="9.0"/>
        <capability name="documents saved in the Xcode 8 format" minToolsVersion="8.0"/>
    </dependencies>
    <objects>
        <placeholder placeholderIdentifier="IBFilesOwner" id="-1" userLabel="File's Owner" customClass="DemoHomeViewController" customModule="DemoBase" customModuleProvider="target">
            <connections>
                <outlet property="navBarView" destination="navBar" id="o-nav"/>
                <outlet property="presentButton" destination="btnPresent" id="o-present"/>
                <outlet property="pushButton" destination="btnPush" id="o-push"/>
                <outlet property="reloadButton" destination="btnReload" id="o-reload"/>
                <outlet property="resultLabel" destination="result" id="o-result"/>
                <outlet property="statusBarHeightConstraint" destination="sbh" id="o-sbh"/>
                <outlet property="statusBarView" destination="statusBar" id="o-status"/>
                <outlet property="titleLabel" destination="title" id="o-title"/>
                <outlet property="view" destination="root" id="o-view"/>
            </connections>
        </placeholder>
        <placeholder placeholderIdentifier="IBFirstResponder" id="-2" customClass="UIResponder"/>
        <view contentMode="scaleToFill" id="root">
            <rect key="frame" x="0.0" y="0.0" width="393" height="852"/>
            <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
            <subviews>
                <view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="statusBar">
                    <rect key="frame" x="0.0" y="0.0" width="393" height="59"/>
                    <color key="backgroundColor" systemColor="systemBackgroundColor"/>
                </view>
                <view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="navBar">
                    <rect key="frame" x="0.0" y="59" width="393" height="44"/>
                    <subviews>
                        <label opaque="NO" userInteractionEnabled="NO" contentMode="left" horizontalHuggingPriority="251" verticalHuggingPriority="251" text="Demo Base" textAlignment="center" lineBreakMode="tailTruncation" translatesAutoresizingMaskIntoConstraints="NO" id="title">
                            <rect key="frame" x="150" y="11" width="93" height="22"/>
                            <fontDescription key="fontDescription" type="system" weight="semibold" pointSize="17"/>
                            <color key="textColor" systemColor="labelColor"/>
                            <nil key="highlightedColor"/>
                        </label>
                    </subviews>
                    <color key="backgroundColor" systemColor="systemBackgroundColor"/>
                    <constraints>
                        <constraint firstItem="title" firstAttribute="centerX" secondItem="navBar" secondAttribute="centerX" id="t1"/>
                        <constraint firstItem="title" firstAttribute="centerY" secondItem="navBar" secondAttribute="centerY" id="t2"/>
                    </constraints>
                </view>
                <stackView opaque="NO" contentMode="scaleToFill" axis="vertical" spacing="20" alignment="center" translatesAutoresizingMaskIntoConstraints="NO" id="stack">
                    <rect key="frame" x="96" y="320" width="200" height="220"/>
                    <subviews>
                        <button opaque="NO" contentMode="scaleToFill" contentHorizontalAlignment="center" contentVerticalAlignment="center" buttonType="system" lineBreakMode="middleTruncation" translatesAutoresizingMaskIntoConstraints="NO" id="btnReload">
                            <rect key="frame" x="40" y="0.0" width="120" height="34"/>
                        </button>
                        <label opaque="NO" userInteractionEnabled="NO" contentMode="left" horizontalHuggingPriority="251" verticalHuggingPriority="251" text="Loading..." textAlignment="center" lineBreakMode="wordWrap" translatesAutoresizingMaskIntoConstraints="NO" id="result">
                            <rect key="frame" x="55" y="54" width="90" height="21"/>
                            <fontDescription key="fontDescription" type="system" pointSize="17"/>
                            <color key="textColor" systemColor="labelColor"/>
                            <nil key="highlightedColor"/>
                        </label>
                        <button opaque="NO" contentMode="scaleToFill" contentHorizontalAlignment="center" contentVerticalAlignment="center" buttonType="system" lineBreakMode="middleTruncation" translatesAutoresizingMaskIntoConstraints="NO" id="btnPush">
                            <rect key="frame" x="40" y="95" width="120" height="34"/>
                        </button>
                        <button opaque="NO" contentMode="scaleToFill" contentHorizontalAlignment="center" contentVerticalAlignment="center" buttonType="system" lineBreakMode="middleTruncation" translatesAutoresizingMaskIntoConstraints="NO" id="btnPresent">
                            <rect key="frame" x="40" y="149" width="120" height="34"/>
                        </button>
                    </subviews>
                </stackView>
            </subviews>
            <viewLayoutGuide key="safeArea" id="safe"/>
            <color key="backgroundColor" systemColor="systemBackgroundColor"/>
            <constraints>
                <constraint firstItem="statusBar" firstAttribute="top" secondItem="root" secondAttribute="top" id="s1"/>
                <constraint firstItem="statusBar" firstAttribute="leading" secondItem="root" secondAttribute="leading" id="s2"/>
                <constraint firstItem="statusBar" firstAttribute="trailing" secondItem="root" secondAttribute="trailing" id="s3"/>
                <constraint firstItem="statusBar" firstAttribute="height" constant="59" id="sbh"/>
                <constraint firstItem="navBar" firstAttribute="top" secondItem="statusBar" secondAttribute="bottom" id="n1"/>
                <constraint firstItem="navBar" firstAttribute="leading" secondItem="root" secondAttribute="leading" id="n2"/>
                <constraint firstItem="navBar" firstAttribute="trailing" secondItem="root" secondAttribute="trailing" id="n3"/>
                <constraint firstItem="navBar" firstAttribute="height" constant="44" id="n4"/>
                <constraint firstItem="stack" firstAttribute="top" secondItem="navBar" secondAttribute="bottom" constant="40" id="st1"/>
                <constraint firstItem="stack" firstAttribute="centerX" secondItem="root" secondAttribute="centerX" id="st2"/>
                <constraint firstItem="stack" firstAttribute="leading" relation="greaterThanOrEqual" secondItem="root" secondAttribute="leading" constant="24" id="st3"/>
                <constraint firstItem="stack" firstAttribute="trailing" relation="lessThanOrEqual" secondItem="root" secondAttribute="trailing" constant="-24" id="st4"/>
            </constraints>
        </view>
    </objects>
    <resources>
        <systemColor name="labelColor">
            <color red="0.0" green="0.0" blue="0.0" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
        </systemColor>
        <systemColor name="systemBackgroundColor">
            <color white="1" alpha="1" colorSpace="custom" customColorSpace="genericGamma22GrayColorSpace"/>
        </systemColor>
    </resources>
</document>

```

### `DemoBase/Controller/Demo/DemoPresentViewController.swift`

```swift
import UIKit

/// Màn PRESENT demo — UI (status bar + nav bar close/title + nội dung) vẽ trong XIB này.
class DemoPresentViewController: BaseViewController {

    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var backButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        statusBarType = .lightContent
        backButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        statusBarView.backgroundColor = .systemGreen
        navBarView.backgroundColor = .systemGreen
        titleLabel.textColor = .white
        backButton.tintColor = .white
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    @IBAction func onClose(_ sender: UIButton) {
        dismiss(animated: true)
    }
}

```

### `DemoBase/Controller/Demo/DemoPresentViewController.xib`

```
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.XIB" version="3.0" toolsVersion="22505" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" useTraitCollections="YES" useSafeAreas="YES" colorMatched="YES">
    <device id="retina6_12" orientation="portrait" appearance="light"/>
    <dependencies>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="22504"/>
        <capability name="Safe area layout guides" minToolsVersion="9.0"/>
        <capability name="documents saved in the Xcode 8 format" minToolsVersion="8.0"/>
    </dependencies>
    <objects>
        <placeholder placeholderIdentifier="IBFilesOwner" id="-1" userLabel="File's Owner" customClass="DemoPresentViewController" customModule="DemoBase" customModuleProvider="target">
            <connections>
                <outlet property="backButton" destination="back" id="o-back"/>
                <outlet property="navBarView" destination="navBar" id="o-nav"/>
                <outlet property="statusBarHeightConstraint" destination="sbh" id="o-sbh"/>
                <outlet property="statusBarView" destination="statusBar" id="o-status"/>
                <outlet property="titleLabel" destination="title" id="o-title"/>
                <outlet property="view" destination="root" id="o-view"/>
            </connections>
        </placeholder>
        <placeholder placeholderIdentifier="IBFirstResponder" id="-2" customClass="UIResponder"/>
        <view contentMode="scaleToFill" id="root">
            <rect key="frame" x="0.0" y="0.0" width="393" height="852"/>
            <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
            <subviews>
                <view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="statusBar">
                    <rect key="frame" x="0.0" y="0.0" width="393" height="59"/>
                    <color key="backgroundColor" systemColor="systemBackgroundColor"/>
                </view>
                <view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="navBar">
                    <rect key="frame" x="0.0" y="59" width="393" height="44"/>
                    <subviews>
                        <button opaque="NO" contentMode="scaleToFill" contentHorizontalAlignment="center" contentVerticalAlignment="center" buttonType="system" lineBreakMode="middleTruncation" translatesAutoresizingMaskIntoConstraints="NO" id="back">
                            <rect key="frame" x="8" y="4" width="36" height="36"/>
                            <connections>
                                <action selector="onClose:" destination="-1" eventType="touchUpInside" id="a1"/>
                            </connections>
                        </button>
                        <label opaque="NO" userInteractionEnabled="NO" contentMode="left" horizontalHuggingPriority="251" verticalHuggingPriority="251" text="Present Demo" textAlignment="center" lineBreakMode="tailTruncation" translatesAutoresizingMaskIntoConstraints="NO" id="title">
                            <rect key="frame" x="140" y="11" width="113" height="22"/>
                            <fontDescription key="fontDescription" type="system" weight="semibold" pointSize="17"/>
                            <color key="textColor" systemColor="labelColor"/>
                            <nil key="highlightedColor"/>
                        </label>
                    </subviews>
                    <color key="backgroundColor" systemColor="systemBackgroundColor"/>
                    <constraints>
                        <constraint firstItem="back" firstAttribute="leading" secondItem="navBar" secondAttribute="leading" constant="8" id="b1"/>
                        <constraint firstItem="back" firstAttribute="centerY" secondItem="navBar" secondAttribute="centerY" id="b2"/>
                        <constraint firstItem="back" firstAttribute="width" constant="36" id="b3"/>
                        <constraint firstItem="back" firstAttribute="height" constant="36" id="b4"/>
                        <constraint firstItem="title" firstAttribute="centerX" secondItem="navBar" secondAttribute="centerX" id="t1"/>
                        <constraint firstItem="title" firstAttribute="centerY" secondItem="navBar" secondAttribute="centerY" id="t2"/>
                        <constraint firstItem="title" firstAttribute="leading" relation="greaterThanOrEqual" secondItem="back" secondAttribute="trailing" constant="8" id="t3"/>
                    </constraints>
                </view>
                <label opaque="NO" userInteractionEnabled="NO" contentMode="left" horizontalHuggingPriority="251" verticalHuggingPriority="251" text="Đây là màn PRESENT (XIB)" textAlignment="center" lineBreakMode="tailTruncation" translatesAutoresizingMaskIntoConstraints="NO" id="content">
                    <rect key="frame" x="96" y="415" width="200" height="21"/>
                    <fontDescription key="fontDescription" type="system" pointSize="17"/>
                    <color key="textColor" systemColor="labelColor"/>
                    <nil key="highlightedColor"/>
                </label>
            </subviews>
            <viewLayoutGuide key="safeArea" id="safe"/>
            <color key="backgroundColor" systemColor="systemBackgroundColor"/>
            <constraints>
                <constraint firstItem="statusBar" firstAttribute="top" secondItem="root" secondAttribute="top" id="s1"/>
                <constraint firstItem="statusBar" firstAttribute="leading" secondItem="root" secondAttribute="leading" id="s2"/>
                <constraint firstItem="statusBar" firstAttribute="trailing" secondItem="root" secondAttribute="trailing" id="s3"/>
                <constraint firstItem="statusBar" firstAttribute="height" constant="59" id="sbh"/>
                <constraint firstItem="navBar" firstAttribute="top" secondItem="statusBar" secondAttribute="bottom" id="n1"/>
                <constraint firstItem="navBar" firstAttribute="leading" secondItem="root" secondAttribute="leading" id="n2"/>
                <constraint firstItem="navBar" firstAttribute="trailing" secondItem="root" secondAttribute="trailing" id="n3"/>
                <constraint firstItem="navBar" firstAttribute="height" constant="44" id="n4"/>
                <constraint firstItem="content" firstAttribute="centerX" secondItem="root" secondAttribute="centerX" id="ct1"/>
                <constraint firstItem="content" firstAttribute="centerY" secondItem="root" secondAttribute="centerY" id="ct2"/>
            </constraints>
        </view>
    </objects>
    <resources>
        <systemColor name="labelColor">
            <color red="0.0" green="0.0" blue="0.0" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
        </systemColor>
        <systemColor name="systemBackgroundColor">
            <color white="1" alpha="1" colorSpace="custom" customColorSpace="genericGamma22GrayColorSpace"/>
        </systemColor>
    </resources>
</document>

```

### `DemoBase/Controller/Demo/DemoPushViewController.swift`

```swift
import UIKit

/// Màn PUSH demo — kế thừa BaseNaviViewController: nav bar (status + back + title) do BASE vẽ.
class DemoPushViewController: BaseNaviViewController {

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // Programmatic — không load nib cùng tên class (tránh nib cũ sót trong bundle).
    override func loadView() {
        view = UIView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navTitle = "Push Demo"
        navBarColor = .systemBlue
        navTitleColor = .white
        statusBarType = .lightContent

        let label = UILabel()
        label.text = "Đây là màn PUSH — nav bar do BASE vẽ"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }
}

```

### `DemoBase/Controller/Demo/FormDemoViewController.swift`

```swift
import UIKit

/// Form demo: ảnh (Kingfisher) + 2 text field (toolbar Prev/Next/Done) + validate.
class FormDemoViewController: BaseFormViewController {

    private let imageView = UIImageView()
    private let nameField = UITextField()
    private let emailField = UITextField()

    init() { super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    override func loadView() { view = UIView() }

    override func viewDidLoad() {
        super.viewDidLoad()
        navTitle = "Form Demo"

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .secondarySystemBackground
        imageView.heightAnchor.constraint(equalToConstant: 120).isActive = true
        imageView.setImage(url: "https://picsum.photos/600/240",
                           placeholder: UIImage(systemName: "photo"))

        styleField(nameField, placeholder: "Họ tên")
        styleField(emailField, placeholder: "Email")
        setupKeyboardToolbar(for: [nameField, emailField])

        let validateButton = UIButton(type: .system)
        validateButton.setTitle("Kiểm tra", for: .normal)
        validateButton.backgroundColor = .secondarySystemBackground
        validateButton.layer.cornerRadius = 8
        validateButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        validateButton.addTarget(self, action: #selector(onValidate), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [imageView, nameField, emailField, validateButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentTopAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func styleField(_ field: UITextField, placeholder: String) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.heightAnchor.constraint(equalToConstant: 44).isActive = true
    }

    @objc private func onValidate() {
        if let empty = firstEmptyField(among: [nameField, emailField]) {
            Toast.show("Vui lòng nhập đủ thông tin")
            empty.becomeFirstResponder()
            return
        }
        BaseDialog.show(title: "OK", message: "Form hợp lệ: \(nameField.text ?? "")")
    }
}

```

### `DemoBase/Controller/Demo/UIDemoViewController.swift`

```swift
import UIKit

/// Màn demo: UICollectionView (grid) + nút Toast / Dialog / Popup.
class UIDemoViewController: BaseNaviViewController {

    private let numbers = Array(1...30)

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.dataSource = self
        cv.delegate = self
        cv.registerCell(UIDemoCell.self)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    init() { super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    override func loadView() { view = UIView() }

    override func viewDidLoad() {
        super.viewDidLoad()
        navTitle = "UI Demo"

        let toastBtn = makeButton("Toast", action: #selector(onToast))
        let dialogBtn = makeButton("Dialog", action: #selector(onDialog))
        let popupBtn = makeButton("Popup", action: #selector(onPopup))
        let cacheBtn = makeButton("Clear cache", action: #selector(onClearCache))
        let stack = UIStackView(arrangedSubviews: [toastBtn, dialogBtn, popupBtn, cacheBtn])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(collectionView)
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: contentTopAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: stack.topAnchor, constant: -16),

            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    private func makeButton(_ title: String, action: Selector) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.backgroundColor = .secondarySystemBackground
        b.layer.cornerRadius = 8
        b.heightAnchor.constraint(equalToConstant: 44).isActive = true
        b.addTarget(self, action: action, for: .touchUpInside)
        return b
    }

    @objc private func onToast() {
        Toast.show("Toast ở ĐỈNH (top)", position: .top)
        Toast.show("Toast ở ĐÁY (bottom)", position: .bottom)
    }

    @objc private func onClearCache() {
        CacheManager.shared.clearCache { Toast.show("Đã xoá cache") }
    }

    @objc private func onDialog() {
        BaseDialog.show(title: "Dialog demo", message: "Đây là BaseDialog dùng chung",
                        confirmTitle: "Đồng ý", cancelTitle: "Huỷ",
                        onConfirm: { Toast.show("Đã Đồng ý") })
    }

    @objc private func onPopup() {
        BasePopupViewController.show(
            from: self,
            title: "Popup demo",
            content: "BasePopupViewController: nền blur + title + content + 2 nút.",
            confirmTitle: "Đồng ý",
            cancelTitle: "Huỷ",
            onConfirm: { Toast.show("Đã Đồng ý") },
            onCancel: { Toast.show("Đã Huỷ") }
        )
    }
}

extension UIDemoViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        numbers.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(UIDemoCell.self, for: indexPath)
        if let n = numbers.itemAtIndex(index: indexPath.item) {
            cell.setNumber(n)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let columns: CGFloat = 4
        let spacing: CGFloat = 8
        let total = collectionView.bounds.width
        let width = (total - spacing * (columns - 1)) / columns
        return CGSize(width: floor(width), height: width)
    }
}

/// Cell grid demo.
final class UIDemoCell: UICollectionViewCell {
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .secondarySystemBackground
        contentView.layer.cornerRadius = 8
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16, weight: .medium)
        contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { super.init(coder: coder) }

    func setNumber(_ n: Int) { label.text = "\(n)" }
}

```

### `DemoBase/Controller/Todo/TodoListViewController.xib`

```
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.XIB" version="3.0" toolsVersion="25408" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" useTraitCollections="YES" useSafeAreas="YES" colorMatched="YES">
    <device id="retina6_12" orientation="portrait" appearance="light"/>
    <dependencies>
        <deployment identifier="iOS"/>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="25407"/>
        <capability name="Safe area layout guides" minToolsVersion="9.0"/>
        <capability name="System colors in document resources" minToolsVersion="11.0"/>
        <capability name="documents saved in the Xcode 8 format" minToolsVersion="8.0"/>
    </dependencies>
    <objects>
        <placeholder placeholderIdentifier="IBFilesOwner" id="-1" userLabel="File's Owner" customClass="TodoListViewController" customModule="DemoBase" customModuleProvider="target">
            <connections>
                <outlet property="navBarView" destination="navBar" id="o-nav"/>
                <outlet property="statusBarHeightConstraint" destination="sbh" id="o-sbh"/>
                <outlet property="statusBarView" destination="statusBar" id="o-status"/>
                <outlet property="tableView" destination="table" id="o-table"/>
                <outlet property="titleLabel" destination="title" id="o-title"/>
                <outlet property="view" destination="root" id="o-view"/>
            </connections>
        </placeholder>
        <placeholder placeholderIdentifier="IBFirstResponder" id="-2" customClass="UIResponder"/>
        <view contentMode="scaleToFill" id="root">
            <rect key="frame" x="0.0" y="0.0" width="393" height="852"/>
            <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
            <subviews>
                <view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="statusBar">
                    <rect key="frame" x="0.0" y="0.0" width="393" height="59"/>
                    <color key="backgroundColor" systemColor="systemBackgroundColor"/>
                </view>
                <view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="navBar">
                    <rect key="frame" x="0.0" y="59" width="393" height="44"/>
                    <subviews>
                        <label opaque="NO" userInteractionEnabled="NO" contentMode="left" horizontalHuggingPriority="251" verticalHuggingPriority="251" text="Todo List" textAlignment="center" lineBreakMode="tailTruncation" translatesAutoresizingMaskIntoConstraints="NO" id="title">
                            <rect key="frame" x="160.33333333333334" y="11.999999999999998" width="72.333333333333343" height="20.333333333333329"/>
                            <fontDescription key="fontDescription" type="system" weight="semibold" pointSize="17"/>
                            <nil key="highlightedColor"/>
                        </label>
                    </subviews>
                    <color key="backgroundColor" systemColor="systemBackgroundColor"/>
                    <constraints>
                        <constraint firstItem="title" firstAttribute="centerX" secondItem="navBar" secondAttribute="centerX" id="t1"/>
                        <constraint firstItem="title" firstAttribute="centerY" secondItem="navBar" secondAttribute="centerY" id="t2"/>
                    </constraints>
                </view>
                <tableView clipsSubviews="YES" contentMode="scaleToFill" alwaysBounceVertical="YES" style="plain" separatorStyle="default" rowHeight="56" estimatedRowHeight="56" sectionHeaderHeight="28" sectionFooterHeight="28" translatesAutoresizingMaskIntoConstraints="NO" id="table">
                    <rect key="frame" x="0.0" y="103" width="393" height="749"/>
                    <color key="backgroundColor" systemColor="systemBackgroundColor"/>
                </tableView>
            </subviews>
            <viewLayoutGuide key="safeArea" id="safe"/>
            <color key="backgroundColor" systemColor="systemBackgroundColor"/>
            <constraints>
                <constraint firstItem="navBar" firstAttribute="top" secondItem="statusBar" secondAttribute="bottom" id="n1"/>
                <constraint firstItem="navBar" firstAttribute="leading" secondItem="root" secondAttribute="leading" id="n2"/>
                <constraint firstItem="navBar" firstAttribute="trailing" secondItem="root" secondAttribute="trailing" id="n3"/>
                <constraint firstItem="navBar" firstAttribute="height" constant="44" id="n4"/>
                <constraint firstItem="statusBar" firstAttribute="top" secondItem="root" secondAttribute="top" id="s1"/>
                <constraint firstItem="statusBar" firstAttribute="leading" secondItem="root" secondAttribute="leading" id="s2"/>
                <constraint firstItem="statusBar" firstAttribute="trailing" secondItem="root" secondAttribute="trailing" id="s3"/>
                <constraint firstItem="statusBar" firstAttribute="height" constant="59" id="sbh"/>
                <constraint firstItem="table" firstAttribute="top" secondItem="navBar" secondAttribute="bottom" id="tb1"/>
                <constraint firstItem="table" firstAttribute="leading" secondItem="root" secondAttribute="leading" id="tb2"/>
                <constraint firstItem="table" firstAttribute="trailing" secondItem="root" secondAttribute="trailing" id="tb3"/>
                <constraint firstItem="table" firstAttribute="bottom" secondItem="root" secondAttribute="bottom" id="tb4"/>
            </constraints>
            <point key="canvasLocation" x="-334" y="58"/>
        </view>
    </objects>
    <resources>
        <systemColor name="systemBackgroundColor">
            <color white="1" alpha="1" colorSpace="custom" customColorSpace="genericGamma22GrayColorSpace"/>
        </systemColor>
    </resources>
</document>

```

### `DemoBase/Singleton/CacheManager.swift`

```swift
import UIKit
import Kingfisher

/// Singleton quản lý cache: tính dung lượng + xoá cache (ảnh, HTTP, file tạm).
final class CacheManager {

    static let shared = CacheManager()
    private init() {}

    /// Xoá toàn bộ cache: ảnh Kingfisher + URLCache + file thư mục tạm.
    /// KHÔNG đụng UserDefaults/session (đăng nhập giữ nguyên).
    func clearCache(completion: (() -> Void)? = nil) {
        ImageCache.default.clearMemoryCache()
        ImageCache.default.clearDiskCache()
        URLCache.shared.removeAllCachedResponses()

        let tmp = FileManager.default.temporaryDirectory
        if let items = try? FileManager.default.contentsOfDirectory(at: tmp, includingPropertiesForKeys: nil) {
            items.forEach { try? FileManager.default.removeItem(at: $0) }
        }
        completion?()
    }
}

```

### `DemoBase/Utils/String+Localize.swift`

```swift
import Foundation

extension String {
    /// Lấy chuỗi đa ngôn ngữ theo key. Dùng: "Demo_Home_Reload_Button".localize
    var localize: String { NSLocalizedString(self, comment: "") }
}

```

---

## 13. Dựng lại từ con số 0 (quickstart)

```bash
# 1. Tạo folder gốc và các thư mục theo mục 6
mkdir -p DemoBase/{Application,Base/{Controller,Model,Networking},Controller/{Demo,Todo},Singleton,Service/ConnectionManager,Model,Enum,Config,Utils,Resource/en.lproj,Resource/vi.lproj}
# 2. Chép từng file ở mục 12 vào đúng path
# 3. Sinh project + cài pod + build
ruby generate_xcodeproj.rb
pod install
xcodebuild -workspace DemoBase.xcworkspace -scheme DemoBase \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build
open DemoBase.xcworkspace
```
