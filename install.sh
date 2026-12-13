#!/usr/bin/env bash
# install.sh — copy this repo's 6 visual/media skills into Claude Code, Codex, or Google Antigravity.
#
# Usage:
#   ./install.sh                    # default: ~/.claude/skills/
#   ./install.sh --target codex     # ~/.codex/skills/
#   ./install.sh --target gemini    # ~/.gemini/config/plugins/comad-world/skills/
#   ./install.sh --target all       # install into all detected clients
#
# Safe to re-run: overwrites existing files (takes a .bak-<ts> before each).

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="claude"
if [ "${1:-}" = "--target" ] && [ -n "${2:-}" ]; then
  MODE="$2"
fi
TS="$(date -u +%Y%m%dT%H%M%SZ)"

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }

SKILLS=(comad-image comad-motion comad-pptx comad-infographic comad-app-prototype comad-brand-factory)

copy_dir() {
  local src="$1" dst="$2"
  if [ -d "$dst" ]; then
    local backup="${dst}.bak-${TS}"
    log "backed up existing → $backup"
    mv "$dst" "$backup"
  fi
  cp -R "$src" "$dst"
  log "installed $(basename "$dst") → $dst ($(find "$dst" -type f | wc -l | tr -d ' ') files)"
}

install_into() {
  local skills_dir="$1"
  mkdir -p "$skills_dir"
  for s in "${SKILLS[@]}"; do
    if [ ! -d "$REPO_ROOT/skills/$s" ]; then
      warn "missing source: $REPO_ROOT/skills/$s — skipping"
      continue
    fi
    copy_dir "$REPO_ROOT/skills/$s" "$skills_dir/$s"
  done
  find "$skills_dir" \( -name "*.sh" -o -name "*.cmd" \) \( \
         -path "*/comad-image/*" -o -path "*/comad-motion/*" -o \
         -path "*/comad-pptx/*" -o -path "*/comad-infographic/*" -o \
         -path "*/comad-brand-factory/*" -o -path "*/comad-app-prototype/*" \) -exec chmod +x {} +
}

case "$MODE" in
  claude) install_into "${CLAUDE_HOME:-$HOME/.claude}/skills" ;;
  codex)  install_into "${CODEX_HOME:-$HOME/.codex}/skills" ;;
  gemini) install_into "${GEMINI_HOME:-$HOME/.gemini}/config/plugins/comad-world/skills" ;;
  all)
    install_into "${CLAUDE_HOME:-$HOME/.claude}/skills"
    [ -d "${CODEX_HOME:-$HOME/.codex}" ] && install_into "${CODEX_HOME:-$HOME/.codex}/skills"
    [ -d "${GEMINI_HOME:-$HOME/.gemini}" ] && install_into "${GEMINI_HOME:-$HOME/.gemini}/config/plugins/comad-world/skills"
    ;;
  *) echo "Unknown --target '$MODE' (expected claude|codex|gemini|all)" >&2; exit 1 ;;
esac

echo
log "✅ install complete. 6 visual/media skills installed."
echo
cat <<EOF
Next steps:

1. Run dependency doctor:
     ./doctor.sh

2. Trigger a skill (Claude Code session):
     "이미지 만들어줘 — 미니멀 로고"        → comad-image
     "30초 릴리스 영상 만들어"               → comad-motion
     "5장짜리 deck 만들어줘"                 → comad-pptx
     "before/after 인포그래픽"                → comad-infographic
     "iPhone 앱 프로토타입 3-screen flow"    → comad-app-prototype

3. Sister repos (optional):
     https://github.com/kinkos1234/comad-world             (8 core modules + 3-client adapters)
     https://github.com/kinkos1234/comad-world-extensions  (26 engineering/continuity skills + core hooks)
EOF
