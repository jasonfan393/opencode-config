#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
TARGET_DIR="${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}"
JSON_FILES=("opencode.jsonc" "cli.json")
LINK_MAP=(
  "opencode.jsonc:opencode.jsonc"
  "cli.json:cli.json"
  "global/AGENTS.md:AGENTS.md"
)
CHECK_ONLY=0

if [[ "${1:-}" == "--check" ]]; then
  CHECK_ONLY=1
elif [[ $# -gt 0 ]]; then
  echo "Usage: $0 [--check]" >&2
  exit 2
fi

validate_json() {
  python3 - "$REPO_DIR" "${JSON_FILES[@]}" <<'PY'
import json, os, sys
repo = sys.argv[1]
for name in sys.argv[2:]:
    with open(os.path.join(repo, name), "r", encoding="utf-8") as f:
        json.load(f)
print("json ok")
PY
}

validate_json

mkdir -p "$TARGET_DIR"
TARGET_REAL="$(cd "$TARGET_DIR" && pwd -P)"

if [[ "$REPO_DIR" == "$TARGET_REAL" ]]; then
  echo "warn: repo is cloned directly at $TARGET_REAL; root AGENTS.md is loaded globally instead of global/AGENTS.md"
  echo "warn: recommended layout is cloning elsewhere and running ./sync.sh"
else
  status=0
  ts="$(date +%Y%m%d%H%M%S)"
  for entry in "${LINK_MAP[@]}"; do
    rel_src="${entry%%:*}"
    dst_name="${entry#*:}"
    src="$REPO_DIR/$rel_src"
    dst="$TARGET_REAL/$dst_name"
    if [[ ! -f "$src" ]]; then
      echo "error: missing repo file $src" >&2
      exit 1
    fi
    if [[ -L "$dst" && "$(readlink -f "$dst" 2>/dev/null || true)" == "$src" ]]; then
      echo "ok: $dst -> $src"
      continue
    fi
    if [[ "$CHECK_ONLY" -eq 1 ]]; then
      if [[ ! -e "$dst" && ! -L "$dst" ]]; then
        echo "drift: $dst is missing"
      elif cmp -s "$src" "$dst" 2>/dev/null; then
        echo "drift: $dst matches content but is not symlinked to $src"
      else
        echo "drift: $dst differs from $src"
      fi
      status=1
      continue
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      if cmp -s "$src" "$dst" 2>/dev/null; then
        rm -f "$dst"
      else
        bak="$dst.bak-$ts"
        mv "$dst" "$bak"
        echo "backup: $dst -> $bak"
      fi
    fi
    ln -sfn "$src" "$dst"
    echo "linked: $dst -> $src"
  done
  if [[ "$status" -ne 0 ]]; then
    exit "$status"
  fi
fi

if [[ -n "${OPENROUTER_API_KEY:-}" ]]; then
  echo "env: OPENROUTER_API_KEY is set in current shell"
elif [[ -f "$TARGET_REAL/.env" ]] && grep -qE '^(export[[:space:]]+)?OPENROUTER_API_KEY=' "$TARGET_REAL/.env"; then
  echo "env: OPENROUTER_API_KEY is configured in $TARGET_REAL/.env"
else
  echo "warn: OPENROUTER_API_KEY not found in shell or $TARGET_REAL/.env"
fi
