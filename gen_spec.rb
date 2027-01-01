#!/usr/bin/env ruby
# Sinh phần Appendix "toàn bộ mã nguồn" trong SPEC.md từ CHÍNH các file thật.
# → Ai chỉ có SPEC.md cũng dựng lại project y hệt.
# Chạy lại an toàn: phần appendix cũ (sau marker) bị thay mới, narrative giữ nguyên.
require 'fileutils'

SPEC = 'SPEC.md'
MARKER = "\n<!-- AUTO-APPENDIX: sinh tự động từ file thật, đừng sửa tay bên dưới -->\n"

narrative = File.read(SPEC).split(MARKER).first

# Thứ tự file theo đúng cấu trúc logic
ordered = [
  'DemoBase/Application/AppDelegate.swift',
  'DemoBase/Application/SceneDelegate.swift',
  'DemoBase/Application/LaunchScreen.storyboard',
  'DemoBase/Info.plist',
  'DemoBase/Base/Controller/BaseViewController.swift',
  'DemoBase/Base/Controller/BaseListViewController.swift',
  'DemoBase/Base/Controller/BaseDataModel.swift',
  'DemoBase/Base/Model/BaseEntity.swift',
  'DemoBase/Base/Networking/ServerRequest.swift',
  'DemoBase/Base/Networking/ServerError.swift',
  'DemoBase/Base/Networking/TokenAuthHandler.swift',
  'DemoBase/Base/Networking/BaseServiceOutput.swift',
  'DemoBase/Singleton/AppUser.swift',
  'DemoBase/Singleton/CacheUtils.swift',
  'DemoBase/Singleton/ServerDataProvider.swift',
  'DemoBase/Service/ConnectionManager/HeaderService.swift',
  'DemoBase/Service/SampleService.swift',
  'DemoBase/Controller/Demo/DemoHomeViewController.swift',
  'DemoBase/Controller/Todo/TodoListViewController.swift',
  'DemoBase/Model/SampleModels.swift',
  'DemoBase/Enum/EResponseErrorType.swift',
  'DemoBase/Enum/ELanguage.swift',
  'DemoBase/Config/AppConfig.swift',
  'DemoBase/Utils/Utils.swift',
  'DemoBase/Resource/en.lproj/Localizable.strings',
  'DemoBase/Resource/vi.lproj/Localizable.strings',
  'Podfile',
  'generate_xcodeproj.rb',
  'run_selfcheck.sh'
]

# Gồm cả file nào glob thấy mà chưa liệt kê (đề phòng thêm file mới)
extra = Dir.glob('DemoBase/**/*').select { |f| File.file?(f) } - ordered
files = ordered.select { |f| File.file?(f) } + extra.sort

def lang_of(path)
  case File.extname(path)
  when '.swift' then 'swift'
  when '.plist', '.storyboard' then 'xml'
  when '.rb' then 'ruby'
  when '.sh' then 'bash'
  when '.strings' then 'text'
  else ''
  end
end

out = +MARKER
out << "\n## 12. Toàn bộ mã nguồn — dựng lại project y hệt từ SPEC này\n\n"
out << "> Chỉ cần SPEC.md: tạo cây thư mục mục 6, chép từng file dưới đây đúng path,\n"
out << "> rồi chạy `ruby generate_xcodeproj.rb && pod install` và build bằng `.xcworkspace`.\n\n"
out << "### Cây file cần tạo\n```\n"
files.each { |f| out << f << "\n" }
out << "```\n"

files.each do |f|
  out << "\n### `#{f}`\n\n"
  out << "```#{lang_of(f)}\n"
  out << File.read(f)
  out << "\n```\n"
end

out << "\n---\n\n## 13. Dựng lại từ con số 0 (quickstart)\n\n"
out << "```bash\n"
out << "# 1. Tạo folder gốc và các thư mục theo mục 6\n"
out << "mkdir -p DemoBase/{Application,Base/{Controller,Model,Networking},Controller/{Demo,Todo},Singleton,Service/ConnectionManager,Model,Enum,Config,Utils,Resource/en.lproj,Resource/vi.lproj}\n"
out << "# 2. Chép từng file ở mục 12 vào đúng path\n"
out << "# 3. Sinh project + cài pod + build\n"
out << "ruby generate_xcodeproj.rb\n"
out << "pod install\n"
out << "xcodebuild -workspace DemoBase.xcworkspace -scheme DemoBase \\\n"
out << "  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build\n"
out << "open DemoBase.xcworkspace\n"
out << "```\n"

File.write(SPEC, narrative + out)
puts "SPEC.md updated: #{files.size} files embedded, total #{File.read(SPEC).lines.size} lines"
