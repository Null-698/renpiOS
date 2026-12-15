#!/usr/bin/env bash
set -euo pipefail

project=.build/project/renios/prototype/prototype.xcodeproj
mkdir -p out/diagnostics
xcodebuild -project "$project" -scheme prototype -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$PWD/.build/device" \
  CODE_SIGNING_ALLOWED=NO ARCHS=arm64 build | tee out/diagnostics/device-build.log
app="$PWD/.build/device/Build/Products/Release-iphoneos/reniOS.app"
if [[ -d .build/project/engines ]]; then
  python3 Scripts/embed-engine.py "$app" iphoneos
fi
staging=$(mktemp -d)
trap 'rm -rf -- "$staging"' EXIT
mkdir "$staging/Payload"
ditto "$app" "$staging/Payload/reniOS.app"
build=${GITHUB_RUN_NUMBER:-Local}
plist="$staging/Payload/reniOS.app/Info.plist"
test "$(plutil -extract ReniosBuildNumber raw -o - "$plist")" = "$build"
test "$(plutil -extract CFBundleVersion raw -o - "$plist")" = "${GITHUB_RUN_NUMBER:-1}"
ipa="out/reniOS-build-$build-unsigned.ipa"
ditto -c -k --keepParent "$staging/Payload" "$ipa"
shasum -a 256 "$ipa"
