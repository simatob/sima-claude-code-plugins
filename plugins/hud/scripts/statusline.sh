#!/bin/bash
set -euo pipefail

INPUT=$(cat)
[ -z "$INPUT" ] && exit 0

command -v jq &>/dev/null || exit 0

PARSED=$(echo "$INPUT" | jq -r '
  [
    (.model.display_name // "?"),
    (.cwd // .workspace.project_dir // "?" | split("/") | last),
    (.session_id // "?" | .[0:8]),
    (.context_window.context_window_size // 0 | tostring),
    (.context_window.total_input_tokens // 0 | tostring),
    (if .exceeds_200k_tokens then "true" else "false" end),
    (.cost.total_cost_usd // 0 | . * 100 | round | . / 100 | tostring),
    (.cost.total_api_duration_ms // 0 | tostring),
    (.version // "?"),
    (.cwd // .workspace.project_dir // "?")
  ] | join("\t")
' 2>/dev/null) || exit 0

[ -z "$PARSED" ] && exit 0

IFS=$'\t' read -r MODEL FOLDER SESSION CTX_SIZE CTX_USED EXCEEDS COST API_DUR VERSION CWD <<< "$PARSED"

# Git 정보 가져오기
GIT_REPO=""
GIT_BRANCH=""
if command -v git &>/dev/null; then
  GIT_REPO=$(git -C "$CWD" rev-parse --show-toplevel 2>/dev/null | xargs basename 2>/dev/null || true)
  GIT_BRANCH=$(git -C "$CWD" rev-parse --abbrev-ref HEAD 2>/dev/null || true)
fi

# 토큰 수 포맷 함수
format_tokens() {
  local val=$1
  if [ "$val" -ge 1000000 ] 2>/dev/null; then
    echo "$(( val / 1000000 ))M"
  elif [ "$val" -ge 1000 ] 2>/dev/null; then
    echo "$(( val / 1000 ))K"
  else
    echo "$val"
  fi
}

CTX_MAX_LABEL=$(format_tokens "$CTX_SIZE")
CTX_USED_LABEL=$(format_tokens "$CTX_USED")

# 사용률 계산
PCT=0
if [ "$CTX_SIZE" -gt 0 ] 2>/dev/null; then
  PCT=$(( CTX_USED * 100 / CTX_SIZE ))
fi

# 사용률 기반 색상 (green < 50%, yellow < 80%, red >= 80%)
if [ "$PCT" -ge 80 ]; then
  PCT_COLOR="\033[91m"
elif [ "$PCT" -ge 50 ]; then
  PCT_COLOR="\033[93m"
else
  PCT_COLOR="\033[92m"
fi

# 200K 초과 표시
EXCEED_STR=""
if [ "$EXCEEDS" = "true" ]; then
  EXCEED_STR=" \033[1;5;41;97m ⚠ CONTEXT >200K ⚠ \033[0m"
fi

# 번레이트 계산 (API 시간 기준, $/hr)
BURN_RATE="–"
if [ "$API_DUR" -gt 0 ] 2>/dev/null; then
  BURN_RATE=$(echo "$COST $API_DUR" | awk '{ printf "%.2f", $1 / $2 * 3600000 }')
fi

# 비용 소수점 2자리 보정
COST_FMT=$(printf "%.2f" "$COST" 2>/dev/null || echo "$COST")

# Git 정보 문자열
GIT_STR=""
if [ -n "$GIT_REPO" ] && [ -n "$GIT_BRANCH" ]; then
  GIT_STR=" | \033[1;32m🔀 ${GIT_REPO}:${GIT_BRANCH}\033[0m"
fi

# --- Line 1: 모델명, 폴더명, 세션ID ---
printf "\033[95m🤖 %s\033[0m | \033[1;33m🗂️  %s\033[0m | \033[1;33m🆔 %s\033[0m\n" \
  "$MODEL" "$FOLDER" "$SESSION"

# --- Line 2: 컨텍스트, 200K경고, 비용, 번레이트 ---
printf "\033[96m🧠 %s/%s\033[0m %b(%s%%)\033[0m%b | \033[1;33m💰 \$%s\033[0m | \033[91m🔥 \$%s/hr\033[0m\n" \
  "$CTX_USED_LABEL" "$CTX_MAX_LABEL" "$PCT_COLOR" "$PCT" "$EXCEED_STR" "$COST_FMT" "$BURN_RATE"

# --- Line 3: 버전, Git 정보 ---
printf "\033[1;33m📋 Claude Code v%s\033[0m%b\n" "$VERSION" "$GIT_STR"
