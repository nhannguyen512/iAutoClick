#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-run}"
APP_NAME="iAutoClick"
BUNDLE_ID="com.blackangel.iAutoClick"
MIN_SYSTEM_VERSION="14.0"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"
APP_BINARY="$APP_MACOS/$APP_NAME"
INFO_PLIST="$APP_CONTENTS/Info.plist"
APP_ICON="$ROOT_DIR/Assets/AppIcon.icns"

build_universal_binary() {
  local arm_triple="arm64-apple-macosx14.0"
  local x86_triple="x86_64-apple-macosx14.0"

  if swift build --triple "$arm_triple" && swift build --triple "$x86_triple"; then
    local arm_binary
    local x86_binary
    arm_binary="$(swift build --triple "$arm_triple" --show-bin-path)/$APP_NAME"
    x86_binary="$(swift build --triple "$x86_triple" --show-bin-path)/$APP_NAME"
    lipo -create -output "$APP_BINARY" "$arm_binary" "$x86_binary"
  else
    echo "Universal build failed; falling back to native debug build." >&2
    swift build
    cp "$(swift build --show-bin-path)/$APP_NAME" "$APP_BINARY"
  fi
}

sign_bundle() {
  local identity="${IAUTOCLICK_CODE_SIGN_IDENTITY:-}"
  if [[ -z "$identity" ]]; then
    identity="$(security find-identity -v -p codesigning 2>/dev/null | awk -F'"' '/Apple Development|Developer ID Application|Mac Developer/ { print $2; exit }' || true)"
  fi
  if [[ -z "$identity" ]]; then
    identity="-"
  fi

  codesign --force --deep --sign "$identity" --identifier "$BUNDLE_ID" "$APP_BUNDLE" >/dev/null
}

build_bundle() {
  rm -rf "$APP_BUNDLE"
  mkdir -p "$APP_MACOS" "$APP_RESOURCES"

  build_universal_binary
  chmod +x "$APP_BINARY"

  if [[ -f "$APP_ICON" ]]; then
    cp "$APP_ICON" "$APP_RESOURCES/AppIcon.icns"
  fi

  cat >"$INFO_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>$APP_NAME</string>
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleName</key>
  <string>$APP_NAME</string>
  <key>CFBundleDisplayName</key>
  <string>$APP_NAME</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>NSHumanReadableCopyright</key>
  <string>© 2026 Nguyễn Thiện Nhân - 0909744117</string>
  <key>LSMinimumSystemVersion</key>
  <string>$MIN_SYSTEM_VERSION</string>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

  sign_bundle
}

ensure_bundle() {
  if [[ ! -x "$APP_BINARY" ]]; then
    build_bundle
  fi
}

open_app() {
  pkill -x "$APP_NAME" >/dev/null 2>&1 || true
  /usr/bin/open -n "$APP_BUNDLE"
}

case "$MODE" in
  run)
    ensure_bundle
    open_app
    ;;
  --build|build|--rebuild|rebuild)
    build_bundle
    open_app
    ;;
  --rebuild-verify|rebuild-verify)
    build_bundle
    open_app
    sleep 1
    pgrep -x "$APP_NAME" >/dev/null
    ;;
  --debug|debug)
    ensure_bundle
    pkill -x "$APP_NAME" >/dev/null 2>&1 || true
    lldb -- "$APP_BINARY"
    ;;
  --logs|logs)
    ensure_bundle
    open_app
    /usr/bin/log stream --info --style compact --predicate "process == \"$APP_NAME\""
    ;;
  --telemetry|telemetry)
    ensure_bundle
    open_app
    /usr/bin/log stream --info --style compact --predicate "subsystem == \"$BUNDLE_ID\""
    ;;
  --verify|verify)
    ensure_bundle
    open_app
    sleep 1
    pgrep -x "$APP_NAME" >/dev/null
    ;;
  *)
    echo "usage: $0 [run|--build|--rebuild|--rebuild-verify|--debug|--logs|--telemetry|--verify]" >&2
    exit 2
    ;;
esac
