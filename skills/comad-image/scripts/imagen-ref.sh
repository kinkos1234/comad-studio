#!/usr/bin/env bash
# comad-image · 레퍼런스 이미지 기반 생성 (제품 SKU 일관성)
# codex exec -i <reference...> 로 기준 이미지를 물려 동일 제품의 새 컷을 파생한다.
# Usage: imagen-ref.sh <prompt_file> <target_image_path> <reference.png> [reference2.png ...]
set -euo pipefail

PROMPT_FILE="${1:?prompt file 필요}"; shift
TARGET_PATH="${1:?target path 필요}"; shift
[[ $# -ge 1 ]] || { echo "ERROR: 레퍼런스 이미지 최소 1개 필요" >&2; exit 2; }
REFS=("$@")

command -v codex >/dev/null 2>&1 || { echo "ERROR: codex CLI 없음" >&2; exit 3; }
for r in "${REFS[@]}"; do [[ -f "$r" ]] || { echo "ERROR: 레퍼런스 없음: $r" >&2; exit 2; }; done

FLAG_STATE=$(codex features list 2>&1 | awk '/^image_generation/ {print $NF}' | head -n1)
[[ "$FLAG_STATE" == "true" ]] || codex features enable image_generation >/dev/null 2>&1

mkdir -p "$(dirname "$TARGET_PATH")"
PROMPT_BODY=$(cat "$PROMPT_FILE")

CODEX_PROMPT=$(cat <<EOF
The attached image(s) are the canonical reference for a specific product (a product
reference sheet / hero shot). Using your built-in AI image-generation tool, generate
exactly ONE new image that depicts the SAME product — identical color, silhouette,
proportions, finish and details as the reference — in the new scene/angle described
below. Match the product to the reference as closely as possible; do not redesign it.
Do NOT draw with code/SVG/canvas — use the AI image model.

New scene/description:
${PROMPT_BODY}

After generating, copy the generated original PNG (under ~/.codex/generated_images/)
to this exact path, byte-for-byte (no crop/resize/re-encode):
  ${TARGET_PATH}
Verify with shasum that the original and ${TARGET_PATH} have identical sha1; print both.
EOF
)

IMG_ARGS=(); for r in "${REFS[@]}"; do IMG_ARGS+=(-i "$r"); done
LOG_FILE=$(mktemp -t imagen-ref-log)
STAMP=$(mktemp -t imagen-ref-stamp)
GEN_DIR="$HOME/.codex/generated_images"
echo "[imagen-ref.sh] refs: ${REFS[*]} → target: $TARGET_PATH"

# 주의: codex 의 `-i <FILE>...` 는 variadic 이라 뒤에 오는 prompt positional 까지
# 이미지로 흡수한다. 따라서 prompt 를 먼저, -i 를 맨 끝에 둔다.
if ! codex exec --skip-git-repo-check --dangerously-bypass-approvals-and-sandbox \
    "$CODEX_PROMPT" "${IMG_ARGS[@]}" > "$LOG_FILE" 2>&1 < /dev/null; then
  echo "ERROR: codex exec 실패. log: $LOG_FILE" >&2; tail -40 "$LOG_FILE" >&2; exit 4
fi

if [[ ! -f "$TARGET_PATH" ]]; then
  NEWEST=$(find "$GEN_DIR" -name '*.png' -type f -newer "$STAMP" 2>/dev/null | head -n1)
  [[ -n "$NEWEST" ]] && cp "$NEWEST" "$TARGET_PATH" && echo "[imagen-ref.sh] recovered: $NEWEST"
fi
[[ -f "$TARGET_PATH" ]] || { echo "ERROR: target 미생성" >&2; tail -40 "$LOG_FILE" >&2; exit 5; }

echo "[imagen-ref.sh] SUCCESS  $TARGET_PATH  sha1=$(shasum "$TARGET_PATH" | awk '{print $1}')  log=$LOG_FILE"
