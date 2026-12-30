# AGENTS.md

Instructions for any AI agent reconciling or updating this portable OpenCode configuration repo.

## Ownership

Tracked in this repo (shared across machines):
- `opencode.jsonc` — global OpenCode v2 config (providers, policies, default model)
- `cli.json` — TUI/CLI preferences
- `global/AGENTS.md` — global cross-project OpenCode instructions (symlinked to `~/.config/opencode/AGENTS.md`, kept separate from this repo's root `AGENTS.md`)
- `global/workflows/` — optional on-demand playbooks (symlinked to `~/.config/opencode/workflows/`, loaded only when explicitly requested)
- `sync.sh` — idempotent linker/drift checker for `~/.config/opencode`

Per-machine only (gitignored — **never commit these**):
- `service.json` — background server password generated per install
- `auth.json` — provider/account credentials
- `.env`, `.env.*` — API keys (e.g., `OPENROUTER_API_KEY`)
- `*.bak*`, `node_modules/`

## Reconciling local config with this repo

1. Run `./sync.sh --check` to see whether `~/.config/opencode/{opencode.jsonc,cli.json,AGENTS.md,workflows}` match and are linked to this repo.
2. If local files contain unmerged changes, inspect them with secret fields (`apiKey`, tokens, `headers`) **redacted**. Never copy hardcoded API keys into the repo — replace them with `{env:VAR_NAME}` and store the actual value in `~/.config/opencode/.env` (`chmod 600`).
3. Ask the user before dropping/adding providers or changing the default `model` when local and repo diverge.
4. Once reconciled in this repo, run `./sync.sh` to symlink `opencode.jsonc`, `cli.json`, `global/AGENTS.md`, and `global/workflows` into `~/.config/opencode/` (it preserves `service.json`, `auth.json`, and `.env*`, and backs up any differing non-symlinked path to `*.bak-<timestamp>`).
5. Validate before finishing:
   - `python3 -c "import json; json.load(open('opencode.jsonc')); json.load(open('cli.json'))"`
   - `bash -n sync.sh`
   - Validate `opencode.jsonc` against `https://opencode.ai/config.json` (use `curl -sf`, as default Python urllib user agents may get 403).
   - Run `opencode models` to confirm the expected models load cleanly.
6. If `~/.config/opencode/.env` was created or updated, run `opencode service restart` from a shell with `.env` sourced.

## Config conventions

- Keep `opencode.jsonc` and `cli.json` as **strict JSON** (no comments or trailing commas) so CI's `json.load` check passes.
- Default `model` is `opencode-go/deepseek-v4.1-flash` (requires OpenCode Go login per machine).
- `@anthonyhaussman/opencode-agy-auth@latest` provides `google-agy-acp` (requires `agy >= 1.5.10` and `opencode auth login google-agy-acp` per machine; `./sync.sh` installs plugins into OpenCode's cache if missing).
- `@slkiser/opencode-quota@latest` tracks OpenCode Go and `google-agy-acp` quotas in the TUI footer; it must remain listed **after** `@anthonyhaussman/opencode-agy-auth@latest` in `plugins`.
- Built-in `openrouter` is denied via `policies` because OpenCode v2 has no per-model allowlist and `providers.openrouter.models` merges with the full catalog. Only curated free OpenRouter models live under `providers.openrouter-free`.
- Keep provider secrets out of `opencode.jsonc` using `{env:VAR_NAME}`.
- Only **cloud providers** belong in this repo; local LLM providers (e.g., `llama.cpp`, `ollama`) are per-machine and should not be added here.
- Never commit or push unless the user asks.
