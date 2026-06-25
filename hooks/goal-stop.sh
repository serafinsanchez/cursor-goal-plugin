#!/usr/bin/env bash
set -euo pipefail

input="$(cat)"

python3 - "$input" <<'PY'
import json
import sys
from pathlib import Path

hook_input = json.loads(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1].strip() else {}
goal_path = Path(".cursor/goals/active.json")

if not goal_path.exists():
    print("{}")
    raise SystemExit(0)

try:
    goal = json.loads(goal_path.read_text(encoding="utf-8"))
except (OSError, json.JSONDecodeError):
    print("{}")
    raise SystemExit(0)

if goal.get("status") != "active":
    print("{}")
    raise SystemExit(0)

loop_count = hook_input.get("loop_count", 0)
max_rounds = goal.get("maxRounds", 10)
if loop_count >= max_rounds:
    print("{}")
    raise SystemExit(0)

stopping = goal.get("stoppingCondition", "the stopping condition")
followup = (
    "An active /goal is not complete. Read `.cursor/goals/active.json` and "
    "`.cursor/goals/audit.jsonl`. Continue the Goal Orchestrator loop for the "
    f"next round: goal-planner → goal-implementer → goal-verifier → "
    f"goal-reviewer. Stopping condition: {stopping}. Append an audit entry after "
    "each round. Do not end the session until the verifier confirms the stopping "
    "condition, maxRounds is reached, you are blocked and must escalate, or the "
    "user paused the goal."
)

print(json.dumps({"followup_message": followup}))
PY
