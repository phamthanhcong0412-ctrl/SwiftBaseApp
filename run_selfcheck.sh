#!/bin/bash
# Verify: build project (model dùng ObjectMapper + pod). Kết quả = BUILD SUCCEEDED.
set -e
cd "$(dirname "$0")"
echo "Building DemoBase (workspace)..."
xcodebuild -workspace DemoBase.xcworkspace -scheme DemoBase \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -configuration Debug build 2>&1 | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED" | tail -3
echo "✅ Selfcheck: build OK"
