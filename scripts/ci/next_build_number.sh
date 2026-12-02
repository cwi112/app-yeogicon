#!/usr/bin/env bash
# 다음 iOS 빌드 번호를 정해 출력한다. (Codemagic에서 실행)
#
# 규칙: pubspec.yaml의 빌드 번호(+ 뒤 숫자)와 "TestFlight에 이미 올라간 가장 큰 번호 + 1" 중 큰 값.
#   - 같은 번호로 다시 올리면 App Store Connect가 거절하므로, 손으로 번호를 안 올려도 겹치지 않게 한다.
#   - APP_STORE_APPLE_ID가 없거나 0이면(앱 등록 전 · 설정 전) pubspec 번호를 그대로 쓴다.
set -u
pubspec_build=$(grep -E '^version:' pubspec.yaml | sed -E 's/.*\+([0-9]+).*/\1/')
latest=0

if [ -n "${APP_STORE_APPLE_ID:-}" ] && [ "${APP_STORE_APPLE_ID}" != "0" ]; then
  latest=$(app-store-connect get-latest-testflight-build-number "$APP_STORE_APPLE_ID" 2>/dev/null || echo 0)
fi
case "$latest" in ''|*[!0-9]*) latest=0 ;; esac

next=$((latest + 1))
if [ "$pubspec_build" -gt "$next" ]; then next=$pubspec_build; fi
echo "$next"
