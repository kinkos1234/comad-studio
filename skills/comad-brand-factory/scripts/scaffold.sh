#!/usr/bin/env bash
# comad-brand-factory · 클라이언트 폴더 스캐폴드
# usage: scaffold.sh <brand-slug> [base-dir]
set -euo pipefail

SLUG="${1:?브랜드 slug 필요 (예: bloom-cafe)}"
BASE="${2:-$HOME/clients}"
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT="$BASE/$SLUG"

if [[ -e "$ROOT" ]]; then
  echo "⚠️  이미 존재: $ROOT  (덮어쓰지 않음 — 기존 폴더 사용)"
else
  mkdir -p "$ROOT"/{assets/{images,cards,video,web},deliverables}
  # brand-dna 템플릿 복사 (브랜드명 치환)
  sed "s/{{BRAND_NAME}}/$SLUG/g" "$SKILL_DIR/references/brand-dna-template.md" > "$ROOT/brand-dna.md"
  : > "$ROOT/DESIGN.md"
  : > "$ROOT/brief.md"
  cat > "$ROOT/.qa-evidence.json" <<'JSON'
{ "project": "", "verdict": "PENDING", "checks": {}, "deliverables": [] }
JSON
  echo "✅ scaffold 완료: $ROOT"
fi

echo "ROOT=$ROOT"
find "$ROOT" -maxdepth 2 -type d | sed "s#$ROOT#  .#"
