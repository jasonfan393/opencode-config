# opencode-config

Portable [OpenCode](https://opencode.ai) v2 configuration: global config, TUI preferences, cross-project `AGENTS.md`, and a single `sync.sh` script to set up or drift-check any machine.

## What's configured

- **Default model:** `opencode-go/deepseek-v4.1-flash`
- **`openrouter-free`:** curated free OpenRouter models only (`z-ai/glm-5.3:free`, `google/gemma-4-31b-it:free`, `google/gemma-4-26b-a4b-it:free`), reading `OPENROUTER_API_KEY` via `{env:OPENROUTER_API_KEY}`.
- **Built-in `openrouter`:** denied via `policies` so the full ~500-model catalog never clutters `/models`.
- **Plugin `@anthonyhaussman/opencode-agy-auth@latest`:** adds `google-agy-acp` backed by the local Antigravity CLI (`agy >= 1.5.10`); auto-updates on startup and every 24h.
- **Plugin `@slkiser/opencode-quota@latest`:** tracks OpenCode Go and `google-agy-acp` quotas, shown automatically in the TUI footer below the message box (must stay listed *after* `opencode-agy-auth`). Use `/quota` for limits and `/quota_settings` to customize.
- **Global rules (`global/AGENTS.md`):** symlinked to `~/.config/opencode/AGENTS.md` (kept separate from this repo's root `AGENTS.md`).
- **Optional playbooks (`global/workflows/`):** symlinked to `~/.config/opencode/workflows/`; never auto-loaded, read only when explicitly requested (includes `multi-agent.md`).
- **TUI (`cli.json`):** hides the session sidebar.

Only **cloud providers** live in this repo; local LLM endpoints (e.g., `llama.cpp`, `ollama`) are per-machine.

## Oneshot setup (new machine)

Requires OpenCode v2 (`>= 2.4.0`) on `PATH`, plus `agy >= 1.5.10` if you want `google-agy-acp`.

### 1. Clone and sync

```bash
git clone https://github.com/jasonfan393/opencode-config.git ~/opencode-config
~/opencode-config/sync.sh
```

`sync.sh` validates JSON, symlinks `opencode.jsonc`, `cli.json`, `global/AGENTS.md`, and `global/workflows` into `~/.config/opencode/` (backing up any differing existing path to `*.bak-<timestamp>` and leaving `service.json`, `auth.json`, and `.env*` untouched), installs the required plugins if missing, and prints any remaining per-machine steps.

*(Symlinking is preferred over cloning straight into `~/.config/opencode/` so this repo's root `AGENTS.md` isn't loaded globally in place of `global/AGENTS.md`.)*

### 2. Connect per-machine secrets & logins

1. **OpenRouter API key** (stored in `~/.config/opencode/.env`, `chmod 600`, gitignored):
   ```bash
   read -rsp "OpenRouter API key: " key && echo
   printf 'export OPENROUTER_API_KEY=%q\n' "$key" > ~/.config/opencode/.env
   chmod 600 ~/.config/opencode/.env
   unset key
   grep -q '.config/opencode/.env' ~/.bashrc || echo '[ -f ~/.config/opencode/.env ] && source ~/.config/opencode/.env' >> ~/.bashrc
   source ~/.bashrc
   opencode service restart
   ```
2. **OpenCode Go** (powers the default model `opencode-go/deepseek-v4.1-flash`):
   ```bash
   opencode auth login
   ```
   Select **OpenCode** and sign in.
3. **Antigravity CLI (`google-agy-acp`):**
   - Confirm `agy --version` is `1.5.10` or newer (if `agy` isn't on the background service's `PATH`, run `opencode service set env OPENCODE_AGY_PATH /path/to/agy`).
   - Run `opencode auth login google-agy-acp` and choose **Google login** (after `agy login`), **Gemini API key**, or **Vertex AI**.
   - *(On first use, the plugin installs `opencode-bridge` into `~/.gemini/config/plugins/` and disables `agy`'s built-in `read_file` so file reads go through OpenCode.)*

### 3. Verify

```bash
~/opencode-config/sync.sh --check
opencode plugin list
opencode auth list
opencode models
```

## Updating an existing machine

```bash
git -C ~/opencode-config pull --ff-only
~/opencode-config/sync.sh
```

Or open an AI agent inside `~/opencode-config` — it will pick up `AGENTS.md` and walk through reconciliation automatically.

## Never committed

Per-machine and gitignored:

- `service.json` — background-service password generated per install
- `auth.json` — stored provider/account credentials
- `.env*`, `*.bak*`, `node_modules/`

## Layout

```text
opencode-config/
├── opencode.jsonc   # global config (symlinked to ~/.config/opencode/opencode.jsonc)
├── cli.json         # TUI/CLI preferences (symlinked to ~/.config/opencode/cli.json)
├── global/
│   ├── AGENTS.md    # cross-project preferences (symlinked to ~/.config/opencode/AGENTS.md)
│   └── workflows/   # on-demand playbooks (symlinked to ~/.config/opencode/workflows/)
├── sync.sh          # idempotent linker, plugin check/installer, and drift checker (--check)
└── AGENTS.md        # reconciliation & validation rules for this repo only
```
