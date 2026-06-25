# /goal examples

## Start a goal

```
/goal all tests in test/auth pass and npm run lint is clean
```

```
/goal migrate every CSV in data/raw/ to parquet under data/parquet/; pytest tests/test_schemas.py passes
```

## Lifecycle

```
/goal status
/goal pause
/goal resume
/goal clear
```

## Cloud handoff

```
/goal cloud fix all CI failures on branch feat/checkout; gh pr checks pass
```

Then confirm `/in-cloud` runs in the Agents Window when cloud agents are enabled.

## What a good contract looks like

**Objective:** Fix auth test failures introduced in the JWT refactor.

**Stopping condition:** `npm test -- test/auth` exits 0 and `npm run lint` exits 0.

**Verification commands:**
- `npm test -- test/auth`
- `npm run lint`

**Constraints:**
- Do not change CI workflows
- Do not commit unless asked

## Sample progress report (round 2/10)

```markdown
## Goal progress (round 2/10)

**Objective:** Fix auth test failures from JWT refactor
**Stopping condition:** test/auth green + lint clean
**Checkpoint:** Fixed token expiry assertion in auth.test.ts
**Verified:** 8/12 auth tests pass (was 6/12); lint still failing on auth middleware
**Remaining:** 4 failing tests; 2 lint errors in src/middleware/auth.ts
**Blocked:** no
```
