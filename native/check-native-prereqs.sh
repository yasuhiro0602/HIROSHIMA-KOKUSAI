#!/usr/bin/env bash
# ネイティブビルドの前提チェック（MIKATA flight checklist B）。
# 1つでも欠けたら非0で終了し、xcodebuild には進ませない。
# 特に GoogleService-Info.plist の「仮ファイルのまま push」は過去に
# 起動クラッシュ事故になっているため、ここで必ず止める。
set -uo pipefail
cd "$(dirname "$0")"
fail=0
err() { echo "PREREQ FAIL: $1" >&2; fail=1; }

PLIST="ios/App/App/GoogleService-Info.plist"
INFO="ios/App/App/Info.plist"

# plist から値を読む（macOS は PlistBuddy、無ければ python3 にフォールバック）
plist_get() {
  if [ -x /usr/libexec/PlistBuddy ]; then
    /usr/libexec/PlistBuddy -c "Print :$2" "$1" 2>/dev/null || true
  else
    python3 - "$1" "$2" 2>/dev/null <<'PYEOF' || true
import plistlib, sys
try:
    with open(sys.argv[1], "rb") as f:
        print(plistlib.load(f).get(sys.argv[2], ""))
except Exception:
    pass
PYEOF
  fi
}

if [ ! -f "${PLIST}" ]; then
  err "${PLIST} がありません。Firebase コンソールで iOS アプリ（com.hiroshimakokusai.mikata）を登録し、本物を配置してください"
else
  if grep -q "REPLACE-ME\|YOUR_\|example\|Example" "${PLIST}"; then
    err "${PLIST} にプレースホルダが残っています（仮ファイルは禁止）"
  fi
  REV=$(plist_get "${PLIST}" REVERSED_CLIENT_ID)
  if [ -z "${REV}" ]; then
    err "${PLIST} から REVERSED_CLIENT_ID が読めません"
  elif ! grep -q "${REV}" "${INFO}"; then
    err "Info.plist の URL スキームに REVERSED_CLIENT_ID (${REV}) がありません。CFBundleURLTypes へ追加してください"
  fi
  BUNDLE=$(plist_get "${PLIST}" BUNDLE_ID)
  if [ "${BUNDLE}" != "com.hiroshimakokusai.mikata" ]; then
    err "GoogleService-Info.plist の BUNDLE_ID が com.hiroshimakokusai.mikata ではありません（実際: ${BUNDLE}）"
  fi
fi

# GoogleService-Info.plist が「フォルダに在るだけ」で pbxproj 未組み込みだと
# ビルド成果物に入らずログインが丸ごと死ぬ（大妻・芝浦・広島国際 build2 の真因）。
# ファイル存在ではなく、Resources ビルドフェーズへの組み込み実在で止める。
PBX="ios/App/App.xcodeproj/project.pbxproj"
grep -q "GoogleService-Info.plist in Resources" "${PBX}" \
  || err "project.pbxproj に GoogleService-Info.plist の Resources 組み込みがありません（フォルダ配置だけでは成果物に入りません）"
grep -q "GoogleService-Info.plist \*/ = {isa = PBXFileReference" "${PBX}" \
  || err "project.pbxproj に GoogleService-Info.plist の PBXFileReference がありません"
# AppDelegate が生成テンプレのままだと Google ログインの戻り URL が処理されず
# サインインが完了しない（@capacitor-firebase/authentication の要件）。
grep -q "ApplicationDelegateProxy.shared.application" ios/App/App/AppDelegate.swift \
  || err "AppDelegate.swift に open URL の ApplicationDelegateProxy 転送がありません（生成テンプレのままは禁止）"
# マップ画像は sync-www.sh のコピー対象に入っていないと CI で www/ から消え、
# 実機マップが壊れた画像になる（広島国際 build2 の真因）。一覧と実物の両方を見る。
for f in map-higashihiroshima.jpg map-kure.jpg; do
  grep -q "${f}" sync-www.sh || err "sync-www.sh のコピー対象に ${f} がありません"
  [ -f "www/${f}" ] || err "www/${f} がありません（sync-www.sh 実行後に確認してください）"
  if [ -d ios/App/App/public ]; then
    [ -f "ios/App/App/public/${f}" ] || err "ios/App/App/public/${f} がありません（cap sync 後に確認してください）"
  fi
done

for k in NSLocationWhenInUseUsageDescription NSLocationAlwaysAndWhenInUseUsageDescription NSCameraUsageDescription; do
  grep -q "${k}" "${INFO}" || err "Info.plist に ${k} がありません"
done
grep -q "com.apple.developer.applesignin" ios/App/App/App.entitlements \
  || err "App.entitlements に Sign in with Apple がありません"
grep -q "MikataCampusFence" ios/App/CapApp-SPM/Package.swift \
  || err "CapApp-SPM/Package.swift に MikataCampusFence が登録されていません"
# コメント行（// 以降）を除いた実設定だけを見る。config 内の警告コメントに
# 「enabled: true」という文字列が含まれるため、素の grep では誤検知する。
if sed 's://.*$::' capacitor.config.ts | grep -A3 "CapacitorHttp" | grep -q "enabled: *true"; then
  err "CapacitorHttp が有効化されています（ログイン破壊のため禁止）"
fi
if grep -q "launchShowDuration: 0" capacitor.config.ts; then
  err "launchShowDuration: 0 は禁止です（スプラッシュ保持が無効化されます）"
fi

if [ "${fail}" -ne 0 ]; then
  echo "check-native-prereqs: FAILED" >&2
  exit 1
fi
echo "check-native-prereqs: OK"
