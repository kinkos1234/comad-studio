#!/usr/bin/env bash
# comad-brand-factory · 납품 패키지 생성 (contact sheet + zip)
# usage: package.sh <client-root>
# 전제: deliverables/ 에 QA 통과본이 들어있음. INDEX.md 는 Claude 가 먼저 작성.
set -euo pipefail

ROOT="${1:?클라이언트 루트 경로 필요}"
DELIV="$ROOT/deliverables"
SLUG="$(basename "$ROOT")"
# 날짜는 인자/환경으로 주입 (스킬이 채움). 미지정 시 디렉터리 기준 fally back.
DATE="${BF_DATE:-$(date +%F 2>/dev/null || echo undated)}"

[[ -d "$DELIV" ]] || { echo "❌ deliverables/ 없음: $DELIV"; exit 1; }

# 1) contact sheet — deliverables 의 png/jpg 를 한 장으로 (ImageMagick montage 있으면)
IMGS=$(find "$DELIV" -maxdepth 2 -type f \( -iname '*.png' -o -iname '*.jpg' \) | sort)
if [[ -n "$IMGS" ]] && command -v montage >/dev/null 2>&1; then
  # 라벨 없이 타일만 — 일부 ImageMagick 빌드의 기본 폰트 부재 에러 회피
  if echo "$IMGS" | tr '\n' '\0' | xargs -0 montage -mode Concatenate -tile 3x \
       -geometry 400x400+8+8 -background '#111' "$DELIV/contact-sheet.png" 2>/dev/null \
     && [[ -f "$DELIV/contact-sheet.png" ]]; then
    echo "✅ contact-sheet.png 생성"
  else
    echo "ℹ️  contact sheet 스킵 (montage 폰트/렌더 실패 — 비필수)"
  fi
else
  echo "ℹ️  montage 미설치 또는 이미지 없음 — contact sheet 스킵"
fi

# 2) zip 압축 (deliverables 전체)
ZIP="$ROOT/${SLUG}-deliverables-${DATE}.zip"
( cd "$ROOT" && zip -rq "$ZIP" deliverables ) && echo "✅ 압축: $ZIP"

# 3) 요약
echo "---- 납품 패키지 요약 ----"
echo "산출물 파일 수: $(find "$DELIV" -type f | wc -l | tr -d ' ')"
echo "ZIP: $ZIP ($(du -h "$ZIP" 2>/dev/null | cut -f1))"
[[ -f "$DELIV/INDEX.md" ]] && echo "INDEX.md ✅" || echo "⚠️  INDEX.md 없음 — Claude 가 작성 필요"
