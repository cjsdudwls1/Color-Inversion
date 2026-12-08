#!/usr/bin/env bash
# 색상 반전: 에뮬레이터 + tapflow 로 README 테스트 표를 자동 확인한다.
# 준비: 다른 터미널에서 `tapflow start` (relay+agent, http://localhost:4000)
# 사용: bash .tapflow/run-tests.sh            (현재 HEAD 를 빌드해서 테스트)
#       bash .tapflow/run-tests.sh some.apk   (이미 있는 APK 로 테스트)
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(dirname "$HERE")"
SDK="${ANDROID_HOME:-$LOCALAPPDATA/Android/Sdk}"; ADB="$SDK/platform-tools/adb.exe"
DEV="${DEV:-tapflow-phone}"; PKG=com.cjsdudwls1.colorinversion; KEY=accessibility_display_inversion_enabled
APK="${1:-}"
if [ -z "$APK" ]; then
  # AGP 는 한글 경로(사유)에서 빌드를 거부하므로 ASCII 경로에 복제해서 빌드
  B="$TEMP/colorinversion-build"; rm -rf "$B"; git clone -q "$REPO" "$B" || exit 2
  (cd "$B" && ./gradlew --no-daemon -q assembleRelease) || exit 2   # keystore.properties 없으면 debug 키 서명
  APK="$B/app/build/outputs/apk/release/app-release.apk"
fi
TOKEN=$(sed -nE 's/.*"token": *"([^"]+)".*/\1/p' "$HOME/.config/tapflow/credentials.json")
BUILD=$(curl -sf -X POST http://localhost:4000/api/v1/builds -H "Authorization: Bearer $TOKEN" -F "file=@$APK" | sed -nE 's/^\{"id":([0-9]+).*/\1/p')
[ -n "$BUILD" ] || { echo "빌드 업로드 실패 (tapflow start 실행 중인지 확인)"; exit 2; }
mkdir -p "$HERE/reports"; FAIL=0
run() { tapflow flow run "$HERE/flows/$1.yaml" --device "$DEV" --build "$BUILD" $2 --junit "$HERE/reports/$1.xml" --artifacts "$HERE/artifacts" --timeout 20 --admission-timeout 120 > "$HERE/reports/$1.log" 2>&1; local rc=$?; sed 's/\x1b\[[0-9;]*m//g' "$HERE/reports/$1.log" | grep -E "▶|no element|try:|matched|refused"; [ $rc = 0 ] || FAIL=1; }
val() { "$ADB" -s emulator-5554 shell settings get secure $KEY | tr -d '\r'; }
check() { [ "$(val)" = "$1" ] && echo "    ✓ 시스템 값 $1" || { echo "    ✗ 시스템 값 $(val) (기대 $1)"; FAIL=1; }; }
# 깨끗한 시작 상태: 재설치·pm clear 로는 adb 로 준 권한이 지워지지 않으므로 직접 회수
"$ADB" -s emulator-5554 shell pm revoke $PKG android.permission.WRITE_SECURE_SETTINGS 2>/dev/null
"$ADB" -s emulator-5554 shell settings put secure $KEY 0
"$ADB" -s emulator-5554 shell cmd statusbar collapse >/dev/null 2>&1   # 열려 있는 알림창이 앱을 가리지 않게
run 01-setup-guide ""                                   # 설치 직후(권한 없음)
"$ADB" -s emulator-5554 shell pm grant $PKG android.permission.WRITE_SECURE_SETTINGS
run 02-after-grant "--no-reset --no-install"
run 03-toggle-on  "--no-reset --no-install"; check 1
run 04-toggle-off "--no-reset --no-install"; check 0
"$ADB" -s emulator-5554 shell settings put secure $KEY 1
run 05-outside-change "--no-reset --no-install"
"$ADB" -s emulator-5554 shell settings put secure $KEY 0
# 빠른 설정 타일: 사용자처럼 패널을 내려 탭한다 (cmd statusbar click-tile 은 재설치 직후 클릭이 버려져 테스트로 부적합)
collapse() { "$ADB" -s emulator-5554 shell cmd statusbar collapse >/dev/null 2>&1; }
run 09-qs-tile "--no-reset --no-install"; collapse; check 1
run 09-qs-tile "--no-reset --no-install"; collapse; check 0
"$ADB" -s emulator-5554 shell pm revoke $PKG android.permission.POST_NOTIFICATIONS 2>/dev/null
"$ADB" -s emulator-5554 shell pm clear-permission-flags $PKG android.permission.POST_NOTIFICATIONS user-set user-fixed 2>/dev/null
run 07-pin-notification "--no-reset --no-install"      # 시스템 언어가 영어인 에뮬레이터 기준(Allow)
"$ADB" -s emulator-5554 shell input keyevent KEYCODE_BACK
run 08-add-widget "--no-reset --no-install"
"$ADB" -s emulator-5554 shell input keyevent KEYCODE_BACK
"$ADB" -s emulator-5554 shell pm revoke $PKG android.permission.WRITE_SECURE_SETTINGS
run 06-revoked "--no-reset --no-install"; check 0
CR=$("$ADB" -s emulator-5554 logcat -b crash -d | grep -c "$PKG"); echo "  크래시 로그: ${CR}건"; [ "$CR" = 0 ] || FAIL=1
[ $FAIL = 0 ] && echo "전체 통과" || echo "실패 있음 — .tapflow/artifacts 스크린샷 확인"; exit $FAIL
