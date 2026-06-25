# Goal Orchestrator

Claude Code and Codex-style **`/goal`** for Cursor: autonomous multi-round work toward one verifiable stopping condition, with a team of subagents that separates the worker from the judge.

## Why

Agents often stop too early — mixing what they finished with what still needs proof. This plugin runs an orchestrator loop:

**planner → implementer → verifier → reviewer**

Only the **verifier** can say the stopping condition is met. The **reviewer** is the final quality gate.

## Installation

From Cursor Agent chat (GitHub URL — works before Marketplace listing):

```text
/add-plugin https://github.com/serafinsanchez/cursor-goal-plugin
```

Or from a terminal:

```bash
npx add-plugin https://github.com/serafinsanchez/cursor-goal-plugin -s user -y --target cursor
```

Restart the agent session after install. Then use `/goal` in any project.

After Marketplace approval, install may also work as:

```text
/add-plugin goal-orchestrator
```

## Quick start

Enable **Agent mode** with **auto-run**, then:

```text
/goal all tests in test/auth pass and npm run lint is clean
```

Lifecycle:

```text
/goal status
/goal pause
/goal resume
/goal clear
```

Long jobs:

```text
/goal cloud fix all CI failures; gh pr checks pass
```

Then use `/in-cloud` from the Agents Window.

## Components

### Skill

| Skill | Description |
|-------|-------------|
| `goal` | Orchestrator workflow for `/goal` with persisted state in `.cursor/goals/active.json` |

### Subagents

| Agent | Role |
|-------|------|
| `goal-planner` | One checkpoint per round (readonly) |
| `goal-implementer` | Executes the checkpoint |
| `goal-verifier` | Skeptical validation; runs verification commands (readonly) |
| `goal-reviewer` | Final sign-off when verifier reports goal met (readonly) |

### Command

| Command | Description |
|---------|-------------|
| `/goal` | Start or manage a goal toward a verifiable stopping condition |

## Writing good stopping conditions

Be specific and testable:

- ✅ `TypeScript compiles with zero errors and npm test exits 0`
- ✅ `all tests in test/auth pass and npm run lint is clean`
- ❌ `fix the code` or `make it better`

See [skills/goal/examples.md](skills/goal/examples.md) for more examples.

## Inspired by

- [Claude Code `/goal`](https://code.claude.com) — separate evaluator checks completion after each turn
- [Codex goal mode](https://developers.openai.com/codex/use-cases/follow-goals) — durable objectives with evidence-based audit
- Cursor subagents — planner / implementer / verifier team pattern

## Publish to Marketplace

This repo is structured for the [Cursor plugin format](https://cursor.com/docs/plugins). Submit at [cursor.com/marketplace/publish](https://cursor.com/marketplace/publish).

## License

MIT
