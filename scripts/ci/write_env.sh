#!/usr/bin/env bash
# CI(Codemagic)에서 환경 변수로 .env를 만든다. (마음북 scripts/ci/write_env.sh와 같은 방식)
# 값은 Codemagic → 앱 → Environment variables → 그룹 app_env 에 넣어 둔다.
# 로컬은 .env를 직접 만든다(.env.example 참고).
set -euo pipefail
cd "$(dirname "$0")/../.."

# 꼭 있어야 하는 키 (.env.example과 같게)
KEYS=(NAVER_MAP_CLIENT_ID KAKAO_REST_API_KEY)
# 아직 서버가 없어 비어 있어도 되는 키
OPTIONAL_KEYS=(API_BASE_URL)

if [ ! -f .env ]; then
  MISSING=()
  for KEY in "${KEYS[@]}"; do
    [ -n "${!KEY:-}" ] || MISSING+=("$KEY")
  done
  if [ ${#MISSING[@]} -gt 0 ]; then
    echo "환경 변수가 없습니다: ${MISSING[*]}"
    echo "Codemagic → 앱 → Environment variables → 그룹 app_env 에 넣고, 워크플로 environment.groups에 app_env가 있는지 확인하세요."
    exit 1
  fi
  : > .env
  for KEY in "${KEYS[@]}" "${OPTIONAL_KEYS[@]}"; do
    echo "$KEY=${!KEY:-}" >> .env
  done
  echo ".env 만듦 (${KEYS[*]} ${OPTIONAL_KEYS[*]})"
fi
