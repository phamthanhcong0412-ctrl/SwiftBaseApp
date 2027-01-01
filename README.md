# DemoBase — iOS Project Base (Demo)

Base khung xương cho app iOS mới theo kiến trúc MVC + Service Layer.
Model dùng **Codable** (URLSession). Production đổi sang ObjectMapper (Mappable).

## Cấu trúc (tách theo vai trò)
```
DemoBase/
├── Application/            AppDelegate + SceneDelegate (scene lifecycle, iOS 13+)
│
├── Base/                   ── BASE: khung tái dùng, KHÔNG chứa nghiệp vụ ──
│   ├── Controller/         BaseViewController, BaseListViewController, BaseDataModel
│   ├── Model/              BaseEntity (protocol)
│   └── Networking/         ServerRequest, ServerError, TokenAuthHandler, BaseServiceOutput
│
├── Controller/             ── CONTROLLER: màn hình theo từng module ──
│   ├── Demo/               DemoHomeViewController(.xib), DemoPushViewController(.xib), DemoPresentViewController(.xib)
│   └── Todo/               TodoListViewController(.xib)
│
├── Singleton/              ── SINGLETON: class .shared ──
│   ├── AppUser             session/user
│   ├── CacheUtils          UserDefaults wrapper
│   └── ServerDataProvider  HTTP executor
│
├── Service/                ── SERVICE: static func theo module ──
│   ├── SampleService
│   └── ConnectionManager/  HeaderService
│
├── Model/                  SampleModels (entity cụ thể)
├── Enum/                   EResponseErrorType, ELanguage
├── Config/                 AppConfig (BuildConfigEnum + APIModule)
├── Utils/                  Utils, String+Localize
└── Resource/               en.lproj + vi.lproj/Localizable.strings
```

Phân biệt nhanh:
- **Base/** = abstract/tái dùng (kế thừa, protocol, value model nền).
- **Controller/** = màn hình cụ thể của module.
- **Singleton/** = class có `static let shared`.
- **Service/** = class chỉ chứa `class func` static (không state).

## Base UI / Navigation / Feedback (P0)
- `Base/Controller/BaseNaviViewController.swift`: base có **nav bar tự vẽ** (status bar + back + title + padding 16). Màn con chỉ set `navTitle / navBarColor / navTitleColor`. Demo: `DemoPushViewController` (push từ Home).
- `Base/Controller/BaseViewController+Navigation.swift`: extension **BaseViewController** — `pushVC / presentVC / popVC / popToRoot`.
- `Base/UI/UIViewController+Feedback.swift`: `showLoading / hideLoading`, `showToast`, `showConfirm` (alert async).
- `Utils/String+Localize.swift`: `"KEY".localize` (đa ngôn ngữ).
- `ServerDataProvider`: gặp **401** → `AppUser.logout()` + post `.didReceiveUnauthorized` (auto-logout; nơi observe điều hướng về login).
- `Base/Extension/Array+Safe.swift`: `todos.itemAtIndex(index:)` — lấy phần tử an toàn (nil nếu out of range).
- `Base/Extension/Reusable.swift`: cell **identifier tự = tên class**; `tableView.registerCell(UITableViewCell.self)` + `tableView.dequeueCell(UITableViewCell.self, for: indexPath)`.
- `Base/UI/Toast.swift`: `Toast.show("...")` — toast toàn cục. `Base/UI/BaseDialog.swift`: `BaseDialog.show(title:message:confirm/cancel)`. `Base/UI/BasePopupViewController.swift`: base popup full-screen (nền tối **blur** + title + content + 2 nút Huỷ/Đồng ý với closure) — `BasePopupViewController.show(from:title:content:confirmTitle:cancelTitle:onConfirm:onCancel:)`.
- Tab **UI** (`UIDemoViewController`): demo **UICollectionView** grid + nút Toast/Dialog/Popup. Tab **Danh sách** (`TodoListViewController`): demo **UITableView**.
- `Base/UI/LoadingHUD.swift`: loading HUD (nền mờ + card giữa: spinner + text). `vc.showLoading("Đang xử lý...")` / `vc.hideLoading()`.
- `Singleton/CacheManager.swift`: `CacheManager.shared.clearCache()` — xoá ảnh Kingfisher + URLCache + file tạm (giữ session). `CacheUtils.shared.clearAll()` xoá UserDefaults.
- `Base/UI/AppColor.swift`: singleton `AppColor.shared` — bảng màu design tokens (`primary / textPrimary / background / surface / danger / success`...) + `UIColor(hex:)`.
- `Base/UI/ImageLoader.swift`: `imageView.setImage(url:placeholder:)` — load ảnh remote qua **Kingfisher**. `Base/Controller/BaseFormViewController.swift`: base form (nav + toolbar Prev/Next/Done + `firstEmptyField`).
- 4 tab demo: **API** (network), **Danh sách** (UITableView), **UI** (UICollectionView + Toast/Dialog/Popup), **Form** (ảnh + text field + validate).
- **Mọi màn dùng nav bar tự vẽ trong XIB của nó** (status bar + back + tiêu đề): `DemoHomeViewController(.xib)`, `DemoPushViewController(.xib)`, `DemoPresentViewController(.xib)`, `TodoListViewController(.xib)`. Khởi tạo bằng `XxxViewController(nibName: "XxxViewController", bundle: nil)` — XIB pattern chuẩn, không custom init. `BaseViewController` ẩn nav hệ thống.

## Entry point — app đi vào từ đâu
```
LaunchScreen.storyboard (SPLASH, tĩnh)
 → AppDelegate.didFinishLaunching
 → SceneDelegate.scene(_:willConnectTo:)   ← tạo UIWindow (sửa root ở đây)
 → UITabBarController
    ├─ tab 0 → DemoHomeViewController   ← MÀN ĐẦU hiển thị
    └─ tab 1 → TodoListViewController
```
- **Splash**: `Application/LaunchScreen.storyboard` (Info.plist `UILaunchStoryboardName`). Tĩnh, không code.
- **Root VC**: dựng ở `Application/SceneDelegate.swift` → đổi màn đầu tại đây.
- **Dự án thật**: AppDelegate → (Login nếu chưa đăng nhập) → `TabbarViewController` → tabs module.

## Thêm màn/module mới — bắt đầu từ đâu
Thứ tự: **Controller → Service → Model → wire**.
1. `Controller/{Module}/{Module}ViewController.swift` (kế thừa `BaseViewController` / `BaseListViewController`).
2. `Service/{Module}/{Module}Service.swift` (class func static + `ServerDataProvider.sharedInstance`).
3. `Model/{Module}/...`.
4. Wire: thêm tab ở `SceneDelegate`/`Tabbar` hoặc `navigationController?.pushViewController(...)`.
```swift
// SceneDelegate — thêm tab
let mine = MyViewController()
mine.tabBarItem = UITabBarItem(title: "Mới", image: UIImage(systemName: "star"), tag: 2)
tab.viewControllers = [UINavigationController(rootViewController: mine)]
```

## Generate & build
Đã có pod (Alamofire + ObjectMapper) → **build bằng `.xcworkspace`**:
```bash
cd SwiftBaseApp
pod install                       # lần đầu / khi đổi Podfile
xcodebuild -workspace DemoBase.xcworkspace -scheme DemoBase \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build
```
Mở bằng Xcode: `open DemoBase.xcworkspace`

> Build không cần pod (URLSession) vẫn dùng được `.xcodeproj`:
> `xcodebuild -project DemoBase.xcodeproj ...` — nhưng khi đã `pod install` thì phải dùng workspace.

> ⚠️ `generate_xcodeproj.rb` ghi đè `.xcodeproj` → mất tích hợp pod. Nếu đã có pod: chạy lại `pod install` sau khi generate.

## Đổi sang production (Alamofire + ObjectMapper)
1. `Podfile` đã có `pod 'Alamofire'`, `pod 'ObjectMapper'` → `pod install` (đã chạy).
2. Thay ruột `ServerDataProvider` bằng Alamofire Session + JWTAuthHandler interceptor.
3. Đổi model `Codable` → `Mappable` (ObjectMapper).

Chi tiết đầy đủ: xem `SPEC.md`.
