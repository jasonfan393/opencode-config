# opencode-config

My portable [OpenCode](https://opencode.ai) v2 configuration (`opencode.jsonc` + `cli.json`), with a small `sync.sh` script and `AGENTS.md` so any machine (or agent) can keep `~/.config/opencode/` squared up automatically.

## Providers configured

- **`openrouter-free`** — curated free OpenRouter models only (`z-ai/glm-5.3:free`, `google/gemma-4-31b-it:free`, `google/gemma-4-26b-a4b-it:free`), reading `OPENROUTER_API_KEY` via `{env:OPENROUTER_API_KEY}`.
- Built-in **`openrouter`** is denied via `policies` so the full ~500-model catalog never clutters `/models`.

Only **cloud providers** live in this repo; local LLM endpoints (e.g., `llama.cpp`, `ollama`) are per-machine.

## Install & sync

Requires OpenCode v2 on `PATH`.

### Option 1: Keep repo anywhere and symlink (recommended)

```bash
git clone https://github.com/jasonfan393/opencode-config.git ~/opencode-config
~/opencode-config/sync.sh
```

`sync.sh` symlinks `opencode.jsonc`, `cli.json`, and `global/AGENTS.md` into `~/.config/opencode/` (as `opencode.jsonc`, `cli.json`, and `AGENTS.md`) without touching `service.json`, `auth.json`, or `.env*`, and backs up any differing existing file to `*.bak-<timestamp>`. Run `./sync.sh --check` to verify there is no drift.

*(Note: symlinking is preferred over cloning directly into `~/.config/opencode/` so this repo's root `AGENTS.md` isn't loaded globally in place of `global/AGENTS.md`.)*

### Option 2: Clone straight into `~/.config/opencode`

```bash
mv ~/.config/opencode ~/.config/opencode.backup-$(date +%Y%m%d%H%M%S)
git clone https://github.com/jasonfan393/opencode-config.git ~/.config/opencode
cp -p ~/.config/opencode.backup-*/service.json ~/.config/opencode/service.json 2>/dev/null || true
cp -p ~/.config/opencode.backup-*/auth.json ~/.config/opencode/auth.json 2>/dev/null || true
cp -p ~/.config/opencode.backup-*/.env ~/.config/opencode/.env 2>/dev/null || true
```

## API key setup

Never commit API keys. Store `OPENROUTER_API_KEY` in `~/.config/opencode/.env` (`chmod 600`), source it from your shell profile, and restart OpenCode's background service:

```bash
read -rsp "OpenRouter API key: " key && echo
printf 'export OPENROUTER_API_KEY=%q\n' "$key" > ~/.config/opencode/.env
chmod 600 ~/.config/opencode/.env
unset key
grep -q '.config/opencode/.env' ~/.bashrc || echo '[ -f ~/.config/opencode/.env ] && source ~/.config/opencode/.env' >> ~/.bashrc
source ~/.bashrc
opencode service restart
```

## Update

```bash
git pull --ff-only
./sync.sh --check
```

## Never committed

These stay per-machine and are gitignored:

- `service.json` — background-service password generated per install
- `auth.json` — provider/account credentials
- `.env*`, `*.bak*`, `node_modules/`

## Layout

```text
opencode-config/
├── opencode.jsonc   # global config (symlinked into ~/.config/opencode/)
├── cli.json         # TUI/CLI preferences (symlinked into ~/.config/opencode/)
├── global/
│   └── AGENTS.md    # global workflow preferences (symlinked to ~/.config/opencode/AGENTS.md)
├── sync.sh          # idempotent symlink + drift checker (--check)
└── AGENTS.md        # reconciliation & validation rules for this repo only
```
