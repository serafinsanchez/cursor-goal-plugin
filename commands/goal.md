# Goal

Run autonomous multi-round work toward one **verifiable stopping condition** using a team of subagents: planner → implementer → verifier → reviewer.

This command loads the `goal` skill from the Goal Orchestrator plugin.

```
/goal all tests in test/auth pass and npm run lint is clean
```

## Subcommands

| Command | Action |
|---------|--------|
| `/goal <stopping condition>` | Start or replace the active goal |
| `/goal status` | Show progress |
| `/goal pause` | Pause iteration |
| `/goal resume` | Continue a paused goal |
| `/goal clear` | Abandon the goal |
| `/goal cloud <condition>` | Set goal and hand off to cloud via `/in-cloud` |

## Tips

- Write stopping conditions that are **specific and testable**.
- Enable Agent + auto-run so implementer and verifier can run commands.
- Goal state is persisted in `.cursor/goals/active.json` in your project.

## Related

- `/in-cloud` — long-running cloud agent handoff
- `/loop` — recurring prompts on a schedule
- `/babysit` — PR merge-ready loop
