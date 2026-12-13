#!/usr/bin/env bash
# /pumasi:image — Codex /imagen 호출 래퍼
# Usage: imagen.sh <prompt_file> <target_image_path>

set -euo pipefail

PROMPT_FILE="${1:-}"
TARGET_PATH="${2:-}"

if [[ -z "$PROMPT_FILE" || -z "$TARGET_PATH" ]]; then
  echo "Usage: $0 <prompt_file> <target_image_path>" >&2
  exit 2
fi

if [[ ! -f "$PROMPT_FILE" ]]; then
  echo "ERROR: prompt file not found: $PROMPT_FILE" >&2
  exit 2
fi

# codex 설치 확인
if ! command -v codex >/dev/null 2>&1; then
  echo "ERROR: codex CLI not found. Install: npm install -g @openai/codex" >&2
  exit 3
fi

# 1) feature flag 확인 + 자동 활성화
FLAG_STATE=$(codex features list 2>&1 | awk '/^image_generation/ {print $NF}' | head -n1)
if [[ "$FLAG_STATE" != "true" ]]; then
  echo "[imagen.sh] enabling image_generation feature flag..."
  codex features enable image_generation >/dev/null 2>&1
fi

# 2) 저장 디렉토리 준비
TARGET_DIR=$(dirname "$TARGET_PATH")
mkdir -p "$TARGET_DIR"

# 3) 프롬프트 본문 + 후처리 금지 가드 조합
# codex 0.128+ : `/imagen` 슬래시 커맨드는 TUI 전용 — exec 모드에선 인식 못 함
# (에이전트가 codex --help 만 출력하고 실패). 자연어 지시로 에이전트의 내장 AI
# 이미지 생성 도구를 직접 쓰게 한다.
PROMPT_BODY=$(cat "$PROMPT_FILE")

CODEX_PROMPT=$(cat <<EOF
Generate exactly one image using your built-in AI image-generation tool, from the
description below. Do NOT draw it with ImageMagick / SVG / canvas / code — you must
use the AI image model.

Description:
${PROMPT_BODY}

After the image is generated, copy the generated original PNG (it appears under
~/.codex/generated_images/) to this exact path:
  ${TARGET_PATH}
Rules:
- Copy byte-for-byte. No crop / resize / re-encode / alpha edit / any post-processing.
- Verify with shasum that the generated original and ${TARGET_PATH} have an identical
  sha1, and print both hashes.
EOF
)

# 4) codex exec 호출
LOG_FILE=$(mktemp -t imagen-log)
STAMP=$(mktemp -t imagen-stamp)   # 이 시각 이후 생성된 이미지 추적용 마커
GEN_DIR="$HOME/.codex/generated_images"
echo "[imagen.sh] calling codex (AI image gen) — target: $TARGET_PATH"
echo "[imagen.sh] log: $LOG_FILE"

if ! codex exec \
    --skip-git-repo-check \
    --dangerously-bypass-approvals-and-sandbox \
    "$CODEX_PROMPT" > "$LOG_FILE" 2>&1 < /dev/null; then
  echo "ERROR: codex exec failed. See log: $LOG_FILE" >&2
  tail -50 "$LOG_FILE" >&2
  exit 4
fi

# 5) 결과 파일 — 에이전트가 TARGET 으로 복사 못 했으면 생성분에서 자동 회수.
if [[ ! -f "$TARGET_PATH" ]]; then
  NEWEST=$(find "$GEN_DIR" -name '*.png' -type f -newer "$STAMP" 2>/dev/null | head -n1)
  if [[ -n "$NEWEST" && -f "$NEWEST" ]]; then
    echo "[imagen.sh] agent didn't copy — recovering generated image: $NEWEST"
    cp "$NEWEST" "$TARGET_PATH"
  fi
fi
if [[ ! -f "$TARGET_PATH" ]]; then
  echo "ERROR: target file not created: $TARGET_PATH" >&2
  echo "--- codex log tail ---" >&2
  tail -50 "$LOG_FILE" >&2
  exit 5
fi

# 6) 파일 정보 출력
SIZE=$(wc -c < "$TARGET_PATH" | tr -d ' ')
FILE_INFO=$(file "$TARGET_PATH")
SHA1=$(shasum "$TARGET_PATH" | awk '{print $1}')

cat <<EOF
[imagen.sh] SUCCESS
  path:  $TARGET_PATH
  size:  $SIZE bytes
  info:  $FILE_INFO
  sha1:  $SHA1
  log:   $LOG_FILE
EOF
