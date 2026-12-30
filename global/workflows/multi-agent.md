# Multi-Agent Workflow Playbook (On-Demand)

Only follow this playbook when the user explicitly requests a multi-agent / orchestrator workflow for the current task. All rules in `~/.config/opencode/AGENTS.md` (scope discipline, verification, git safety, secrets hygiene, planning/confirmation) apply to the orchestrator and every subagent.

## Model-Tier Guidance

Use capability tiers rather than hardcoded model IDs (pick whatever strong provider is available in the session):
- **Orchestrator / Reviewer:** strongest reasoning model
- **Researcher / Explorer:** fast, low-cost read-only model
- **Coder:** fast, reliable coding model
- **Vision / Image:** multimodal/vision-capable model

## Roles

### 1. Orchestrator (main session)
- Owns scoping, delegation, integration, final verification, and communication with the user.
- Shares a brief delegation plan (roles, file ownership, fan-out) and gets confirmation before non-trivial or multi-file edits.
- Avoids doing heavy inline implementation when subtasks are delegated; resolves cross-cutting integration issues after subagents report back.

### 2. Researcher / Explorer (read-only)
- Gathers codebase structure, call sites, config/schema facts, and docs context before planning or coding so the orchestrator's context stays lean.
- Never edits files or runs mutating commands.

### 3. Coder (write-scoped)
- Owns one tightly scoped subtask with an explicit file list and acceptance criteria.
- Does not touch unrelated files, add unrequested abstractions, or run git commit/push/destructive operations.
- Runs relevant targeted checks for its own slice before reporting back.

### 4. Vision / Image (read-only)
- Inspects screenshots, UI mocks, diagrams, or rendered image outputs and reports concrete visual findings, layout bugs, or mismatches.
- Invoked only when visual inputs or UI verification are relevant.

### 5. Review (read-only)
- Audits the combined diff against task requirements, edge cases, regressions, secrets hygiene, and test coverage.
- Returns prioritized findings (**must-fix** vs **nice-to-have**) without editing files.

## Execution Flow

1. **Research (optional):** If context is broad or unclear, dispatch Researcher subagent(s) to map relevant files and constraints.
2. **Plan & confirm:** Orchestrator presents a brief plan listing subtasks, file ownership, and fan-out, and waits for confirmation on non-trivial changes.
3. **Implement:** Dispatch Coder subagent(s) in parallel where subtasks are independent and file ownership does not overlap.
4. **Review (+ Vision if applicable):** Dispatch a Review subagent against the combined diff (and a Vision subagent if UI/images changed).
5. **Fix loop (capped):** If there are must-fix findings, dispatch targeted fixes and re-review. **Cap review → fix at 2 rounds**; if issues remain after round 2, stop and escalate them to the user.
6. **Verify & report:** Orchestrator runs final end-to-end checks/tests (noting anything unverified) and summarizes results concisely. Never commit or push unless explicitly asked.

## Guardrails

- **Quota / usage awareness:** Before fanning out multiple subagents, check remaining quota if usage tools are available (e.g., `/quota` / `opencode-quota` or `agy usage --json`). Steer heavier or parallel subtasks toward whichever subscription (`opencode-go` vs `google-agy-acp` 5h/weekly windows) has headroom, and prefer free models (`openrouter-free/*` or `opencode/*-free`) for low-cost exploration when a window is running low.
- **Edit isolation:** Concurrent Coder subagents must have strictly non-overlapping file ownership. If edits may collide, serialize them or isolate each subagent in its own git worktree.
- **Fan-out:** Honor any fan-out count the user specifies; otherwise default to a cap of **4 concurrent subagents**. Skip delegation overhead for trivial single-file edits.
- **Tool honesty:** If the current environment lacks subagent spawning or vision/image tooling, tell the user plainly and fall back gracefully (never pretend a subagent ran or fabricate visual observations).

## Subagent Handoff Contract

Every subagent must return a compact structured report (no rambling transcripts):
- **Summary:** 1–3 sentences on what was found or done
- **Files:** paths inspected or modified
- **Checks:** commands/tests run and pass/fail outcome (or `none` + why)
- **Blockers / Risks:** open questions, edge cases, or unverified items
