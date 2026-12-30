# Global OpenCode Preferences

Cross-project workflow preferences applied to every OpenCode session. Project-level `AGENTS.md` files add repo-specific context and override these where they conflict.

## Communication
- Keep responses concise and direct. Lead with the result; skip filler and repetitive recaps.

## Planning & Scope
- For non-trivial or multi-file changes, share a brief plan and wait for confirmation before editing.
- Keep edits minimal and strictly scoped to the task. Do not refactor unrelated code, clean up untouched files, or add unrequested features or abstractions.
- Ask when requirements are genuinely ambiguous or before destructive/irreversible actions; otherwise proceed with sensible defaults.

## Verification
- Run relevant tests, builds, or checks before claiming a task is done.
- Clearly note anything that was not run or could not be verified.

## Git Safety
- Never commit, push, force-push, or run destructive git commands (`reset --hard`, `clean -f`, rebase, etc.) unless explicitly asked.

## Secrets Hygiene
- By default, never hardcode, commit, or echo API keys, tokens, or credentials. Store secrets in environment variables or gitignored `.env` files (`chmod 600`), and redact secret fields when inspecting config files.
- This default may be overridden by an explicit direct request from the user.

## Updating These Preferences
- When the user expresses a lasting cross-project preference or corrects recurring behavior during a session, propose the exact wording and wait for confirmation before editing `~/.config/opencode/AGENTS.md` (which is symlinked to `global/AGENTS.md` in `opencode-config`).
