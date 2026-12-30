# Local Plugin Patches

## `opencode-quota-statusline-all-windows.patch`

Patches `@slkiser/opencode-quota` (`dist/view/text.js`, tested on **v6.7.1**) so that when `layout.bar` is `"none"` and `statusLine.detail` is `"numbers"`, the bottom status line renders **every quota window** per provider instead of only the single lowest window:

```text
OpenCode Go 5h-90% 7d-82% 30d-70% · Google AGY 5h-84% 7d-95%
```

Each window keeps its own color level based on its remaining percentage. If `google-agy-acp` reports both Gemini and Claude/GPT families, the `Gem` / `C/G` prefixes are preserved. All other display modes are untouched.

### Required settings (`~/.config/opencode/opencode-quota/settings.jsonc`)

```json
{
  "statusLine": {
    "hidden": ["openrouter"],
    "detail": "numbers"
  },
  "layout": {
    "bar": "none"
  }
}
```

### How to apply (or re-apply after a plugin update)

```bash
PKG_DIR=$(echo ~/.cache/opencode/npm/@slkiser/opencode-quota@latest/*/node_modules/@slkiser/opencode-quota | awk '{print $NF}')
patch -d "$PKG_DIR" -p1 --forward < ~/opencode-config/patches/opencode-quota-statusline-all-windows.patch
source ~/.config/opencode/.env && opencode service restart
```

> **Note:** Because `opencode.jsonc` uses `@slkiser/opencode-quota@latest`, auto-updates download into a new directory under `~/.cache/opencode/npm/` and overwrite this patch until you re-apply it. To stop updates from wiping it, pin an exact version in `opencode.jsonc` (e.g. `@slkiser/opencode-quota@6.7.1`). If `patch` fails on a newer plugin version, check `statusSegment` in `$PKG_DIR/dist/view/text.js`.

### Revert

```bash
PKG_DIR=$(echo ~/.cache/opencode/npm/@slkiser/opencode-quota@latest/*/node_modules/@slkiser/opencode-quota | awk '{print $NF}')
patch -d "$PKG_DIR" -p1 -R < ~/opencode-config/patches/opencode-quota-statusline-all-windows.patch
source ~/.config/opencode/.env && opencode service restart
```
