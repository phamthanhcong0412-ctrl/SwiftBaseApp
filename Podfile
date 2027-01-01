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
