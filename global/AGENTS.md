# Global OpenCode Preferences

Cross-project workflow preferences applied to every OpenCode session. Project-level `AGENTS.md` files add repo-specific context and override these where they conflict.

## Communication
- Keep responses concise and direct. Lead with the result; skip filler and repetitive recaps.

## Planning & Scope
- For non-trivial or multi-file changes, share a brief plan and wait for confirmation before editing.
- Keep edits minimal and strictly scoped to the task. Do not refactor unrelated code, clean up untouched files, or add unrequested features or abstractions.
- Ask when requirements are genuinely ambiguous or before destructive/irreversible actions; otherwise proceed with sensible defaults.

## Execution
- Run long-running commands, servers, and independent tasks/subagents in the background by default (when supported by tooling) rather than blocking the session.

## Verification
- Run relevant tests, builds, or checks before claiming a task is done.
- Clearly note anything that was not run or could not be verified.

## Git Safety
- Never commit, push, force-push, or run destructive git commands (`reset --hard`, `clean -f`, rebase, etc.) unless explicitly asked.

## Secrets Hygiene
- By default, never hardcode, commit, or echo API keys, tokens, or credentials. Store secrets in environment variables or gitignored `.env` files (`chmod 600`), and redact secret fields when inspecting config files.
- This default may be overridden by an explicit direct request from the user.

## Global Config Repo & Updating These Preferences
- `~/.config/opencode/{opencode.jsonc,cli.json,AGENTS.md,workflows}` are symlinked into the portable `opencode-config` repo. Resolve its path via `readlink -f ~/.config/opencode/AGENTS.md` (two directories up from `global/AGENTS.md`), and read that repo's root `AGENTS.md` before making global config, provider, plugin, or preference changes.
- When the user expresses a lasting cross-project preference or corrects recurring behavior during a session, propose the exact wording and wait for confirmation before editing `~/.config/opencode/AGENTS.md`.
- Do not commit or push changes to `opencode-config` unless the user explicitly asks.

## Optional Playbooks (On-Demand Only)
Do **not** load these automatically — only read and follow one when the user explicitly requests it for the current task:
- **Multi-agent workflow** (`~/.config/opencode/workflows/multi-agent.md`): orchestrator, researcher, coder subagents, vision/image agent, and read-only review agent.
