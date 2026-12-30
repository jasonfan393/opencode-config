#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
TARGET_DIR="${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}"
JSON_FILES=("opencode.jsonc" "cli.json")
LINK_MAP=(
  "opencode.jsonc:opencode.jsonc"
  "cli.json:cli.json"
  "global/AGENTS.md:AGENTS.md"
  "global/workflows:workflows"
)
REQUIRED_PLUGINS=(
  "google-agy:@anthonyhaussman/opencode-agy-auth@latest"
  "@slkiser/opencode-quota.server:@slkiser/opencode-quota@latest"
)
CHECK_ONLY=0
DRIFT=0

if [[ "${1:-}" == "--check" ]]; then
  CHECK_ONLY=1
elif [[ $# -gt 0 ]]; then
  echo "Usage: $0 [--check]" >&2
  exit 2
fi

python3 - "$REPO_DIR" "${JSON_FILES[@]}" <<'PY'
import json, os, sys
repo = sys.argv[1]
for name in sys.argv[2:]:
    with open(os.path.join(repo, name), "r", encoding="utf-8") as f:
        json.load(f)
print("json ok")
PY

mkdir -p "$TARGET_DIR"
TARGET_REAL="$(cd "$TARGET_DIR" && pwd -P)"

if [[ "$REPO_DIR" == "$TARGET_REAL" ]]; then
  echo "warn: repo is cloned directly at $TARGET_REAL; root AGENTS.md is loaded globally instead of global/AGENTS.md"
  echo "warn: recommended layout is cloning elsewhere and running ./sync.sh"
else
  ts="$(date +%Y%m%d%H%M%S)"
  for entry in "${LINK_MAP[@]}"; do
    rel_src="${entry%%:*}"
    dst_name="${entry#*:}"
    src="$REPO_DIR/$rel_src"
    dst="$TARGET_REAL/$dst_name"
    if [[ ! -e "$src" ]]; then
      echo "error: missing repo path $src" >&2
      exit 1
    fi
    if [[ -L "$dst" && "$(readlink -f "$dst" 2>/dev/null || true)" == "$src" ]]; then
      echo "ok: $dst -> $src"
      continue
    fi
    if [[ "$CHECK_ONLY" -eq 1 ]]; then
      if [[ ! -e "$dst" && ! -L "$dst" ]]; then
        echo "drift: $dst is missing"
      elif [[ -f "$src" && -f "$dst" ]] && cmp -s "$src" "$dst" 2>/dev/null; then
        echo "drift: $dst matches content but is not symlinked to $src"
      else
        echo "drift: $dst differs from $src"
      fi
      DRIFT=1
      continue
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      if [[ -f "$src" && -f "$dst" ]] && cmp -s "$src" "$dst" 2>/dev/null; then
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
fi

if [[ -n "${OPENROUTER_API_KEY:-}" ]]; then
  echo "env: OPENROUTER_API_KEY is set in current shell"
elif [[ -f "$TARGET_REAL/.env" ]] && grep -qE '^(export[[:space:]]+)?OPENROUTER_API_KEY=' "$TARGET_REAL/.env"; then
  echo "env: OPENROUTER_API_KEY is configured in $TARGET_REAL/.env"
else
  echo "warn: OPENROUTER_API_KEY not found in shell or $TARGET_REAL/.env"
fi

if command -v opencode >/dev/null 2>&1; then
  plugin_out="$(opencode plugin list 2>/dev/null || true)"
  plugin_ids="$(printf '%s\n' "$plugin_out" | awk 'NR>1 {print $1}')"
  for entry in "${REQUIRED_PLUGINS[@]}"; do
    plugin_id="${entry%%:*}"
    plugin_pkg="${entry#*:}"
    if printf '%s\n' "$plugin_ids" | grep -qxF "$plugin_id"; then
      echo "ok: plugin ${plugin_id} is installed"
    elif [[ "$CHECK_ONLY" -eq 1 ]]; then
      echo "drift: plugin ${plugin_id} is not installed (run: opencode plugin add ${plugin_pkg})"
      DRIFT=1
    else
      echo "installing plugin: ${plugin_pkg}"
      opencode plugin add "$plugin_pkg"
    fi
  done

  auth_out="$(opencode auth list 2>/dev/null || true)"
  echo "$auth_out" | grep -q "Antigravity CLI (ACP)" \
    && echo "ok: auth Antigravity CLI (ACP)" \
    || echo "todo: run 'opencode auth login google-agy-acp'"
  echo "$auth_out" | grep -qE "^OpenCode[[:space:]]" \
    && echo "ok: auth OpenCode (Go)" \
    || echo "todo: run 'opencode auth login' and connect OpenCode (for opencode-go/deepseek-v4.1-flash)"
else
  echo "warn: opencode not found on PATH"
fi

if command -v agy >/dev/null 2>&1; then
  echo "ok: agy $(agy --version 2>/dev/null || echo 'unknown') at $(command -v agy)"
else
  echo "warn: agy not found on PATH (needed for google-agy-acp; or run: opencode service set env OPENCODE_AGY_PATH /path/to/agy)"
fi

exit "$DRIFT"
