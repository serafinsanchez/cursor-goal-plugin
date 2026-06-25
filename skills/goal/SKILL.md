---
name: goal
description: >-
  Run an orchestrator-style flow toward a single verifiable objective using
  planner, implementer, verifier, and reviewer subagents in multiple rounds.
  Use when the user invokes /goal, sets a completion condition, wants autonomous
  multi-round work, or asks for a team-of-agents workflow toward one goal.
disable-model-invocation: true
---
# Goal

Autonomous multi-round orchestration toward one **stopping condition**. Inspired by Claude Code `/goal` and Codex goal mode: the agent that works and the agent that decides it's done are separate.

## Parse

Accept `/goal [subcommand] <text>`.

| Subcommand | Behavior |
|------------|----------|
| *(none)* or `set` | Start or replace the active goal with `<text>` |
| `status` | Show objective, round, checkpoints, last verifier result |
| `pause` | Pause the active goal (keep state, stop iterating) |
| `resume` | Resume a paused goal |
| `clear` | Abandon the active goal and delete state |
| `cloud` | Same as set, but hand off to a cloud agent via `/in-cloud` |

Empty prompt after `/goal`: show usage and ask for a verifiable stopping condition.

### Good stopping conditions

Verifiable, evidence-based, scoped:

- `all tests in test/auth pass and npm run lint is clean`
- `TypeScript compiles with zero errors and the checkout flow e2e test passes`
- `migrate all CSV files in data/ to parquet; schema tests pass`

Avoid vague goals like "fix the code" or "make it better".

If the user's goal is vague, help tighten it into objective + stopping condition + verification commands before starting.

## Goal contract

On `/goal set`, write or replace `.cursor/goals/active.json`:

```json
{
  "objective": "What to achieve (1-3 sentences)",
  "stoppingCondition": "Verifiable done criteria (copied from user)",
  "verificationCommands": ["commands that prove progress"],
  "constraints": ["scope limits, files to avoid, no-commit unless asked"],
  "status": "active",
  "round": 0,
  "maxRounds": 10,
  "checkpoints": [],
  "lastVerifierVerdict": null,
  "startedAt": "ISO-8601",
  "updatedAt": "ISO-8601"
}
```

Infer `verificationCommands` from the stopping condition (test suites, linters, build commands). Ask only when unclear.

Respect user rules: do not commit unless explicitly requested; honor project conventions.

Also create `.cursor/goals/audit.jsonl` if missing. After each round, append one JSON line:

```json
{"round":1,"at":"ISO-8601","checkpoint":"…","verifierGoalMet":false,"evidence":["cmd → exit 0"],"remaining":"…"}
```

This is the **audit surface** — durable evidence the community asked for alongside `active.json`.

## Do not stop early

Cursor staff note that a plain skill cannot enforce continuation. This plugin adds a **`stop` hook** that re-injects a follow-up when:

- `.cursor/goals/active.json` exists with `"status": "active"`
- The stopping condition is not yet marked `"complete"`
- `loop_count` is below `maxRounds`

If the agent tries to end the turn while a goal is active, the hook tells it to continue the orchestrator loop. This is the pragmatic auto-resume pattern — not identical to native Claude/Codex goal lifecycle, but closer than prompt-only skills.

If the hook does not fire (disabled hooks, loop limit reached), **you** must still continue rounds manually until verifier passes or you escalate.

## Orchestrator loop

You are the **orchestrator**. Do not implement directly unless a subagent is blocked and a minimal unblock is required. Delegate via the Task tool to the bundled subagents: `goal-planner`, `goal-implementer`, `goal-verifier`, `goal-reviewer`.

Run rounds until **verifier confirms stopping condition** OR **maxRounds reached** OR **blocked on user input**.

```
while status == "active" and round < maxRounds:
  round += 1
  plan      = goal-planner(objective, stoppingCondition, checkpoints, lastVerifierVerdict)
  result    = goal-implementer(plan.currentCheckpoint, constraints)
  verdict   = goal-verifier(stoppingCondition, verificationCommands, result)
  update active.json (checkpoints, lastVerifierVerdict, updatedAt)
  append audit.jsonl entry for this round
  if verdict.met:
    review = goal-reviewer(objective, stoppingCondition, all changes)
    if review.approved:
      status = "complete"; summarize; optionally clear or archive
      break
    else:
      lastVerifierVerdict = review.issues; continue
  else:
    lastVerifierVerdict = verdict; continue
```

### Subagent invocation

Launch subagents **sequentially** (foreground) within each round. Pass full context in the prompt — subagents start with clean context.

| Subagent | When | Mode |
|----------|------|------|
| `goal-planner` | Start of each round | Foreground |
| `goal-implementer` | After planner | Foreground |
| `goal-verifier` | After implementer | Foreground, readonly |
| `goal-reviewer` | Only when verifier says met | Foreground, readonly |

Parallelize only independent exploration (e.g. codebase search) inside a subagent — not across planner/implementer/verifier in the same round.

### Round discipline

- **One checkpoint per round.** Planner picks the single highest-value next checkpoint.
- **Verifier is skeptical.** It runs verification commands and rejects claims without evidence.
- **Cap replans.** After 3 consecutive verifier failures on the same checkpoint, escalate to the user with a concise blocker summary.
- **Do not mark complete** until verifier + reviewer both pass.

## Progress reports

After each round, post a compact status block:

```markdown
## Goal progress (round N/M)

**Objective:** …
**Stopping condition:** …
**Checkpoint:** what was attempted this round
**Verified:** commands run + pass/fail
**Remaining:** what verifier says is left
**Blocked:** yes/no — if yes, what you need from the user
```

Keep reports short. Do not dump subagent logs into the main thread.

## Lifecycle commands

### `/goal status`

Read `.cursor/goals/active.json`. Show status, round, checkpoints, last verifier verdict. If no active goal, say so.

### `/goal pause`

Set `status` to `paused` in active.json. Confirm paused; do not start new rounds until resume.

### `/goal resume`

Set `status` to `active`. Continue from the next round using saved state.

### `/goal clear`

Delete `.cursor/goals/active.json` (or move to `.cursor/goals/archive/<timestamp>.json` if the user might want history). Confirm cleared.

## Cloud handoff

For long-running goals (large migrations, multi-hour test-fix loops):

1. Write the goal contract to `.cursor/goals/active.json` first.
2. Tell the user to run `/in-cloud` with the goal objective, or use `/goal cloud <stopping condition>` when cloud agents are available.
3. Cloud agents use team MCP config from [cursor.com/agents](https://cursor.com/agents), not local MCP.

If cloud subagent spawn is unavailable in the session, say: link the repo at [cursor.com/dashboard](https://cursor.com/dashboard) and use `/in-cloud` from the Agents Window.

## Agent + auto-run

This workflow is designed for Agent mode with auto-run enabled:

- Implementer runs tests and linters without asking each time.
- Verifier always runs verification commands.
- Pause automatically when blocked (missing secrets, ambiguous requirements, destructive ops).

## Completion

When the goal is met:

1. Log the achieved stopping condition and evidence (commands + outputs summary).
2. Set `status` to `complete` in active.json.
3. Give a final summary: what changed, what was verified, any follow-ups outside scope.
4. Ask whether to `/goal clear` or keep state for reference.

## Anti-patterns

- Do not let the implementer declare the goal done — only the verifier decides `met`.
- Do not skip verifier because "it looks fine."
- Do not expand scope mid-goal without user approval.
- Do not burn maxRounds on repeated identical failures — escalate instead.

## Honest limits (vs native Goal Mode)

This plugin is a **community plugin**, not Cursor first-class Goal Mode. It provides:

| Native Goal Mode ask | This plugin |
|----------------------|-------------|
| Durable goal object | `active.json` + `audit.jsonl` |
| Separate stop decision | `goal-verifier` subagent |
| Agent must not stop early | `stop` hook auto-resume (up to `maxRounds`) |
| Hours/days unattended | Use `/goal cloud` + Cloud Agents; local sessions depend on Cursor staying open |
| Built-in `/goal pause\|resume\|clear` | Skill subcommands + JSON state |

For multi-hour unmanned runs, prefer **Cloud Agents** with `/in-cloud` after setting the goal contract.

## Examples

See [examples.md](examples.md).
