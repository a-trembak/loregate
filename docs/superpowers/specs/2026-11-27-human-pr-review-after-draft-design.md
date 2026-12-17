# Human pull request review after draft (pipeline)

## Status

`approved`

## Goal

On the Loregate quality pipeline, automated engineer-review runs before product commits. The human look at the change set happens **after** a draft GitHub pull request exists, using Cursor / GitHub Files changed on that draft — not Local Git Changes before commit. Teach-review miss on the pipeline path runs after the human approves that draft look, then Pipeline finale.

Success: a full / fast / issue run never requires Local Diff Review or `approve-diff` before `propose-commit`; after draft create, skill `human-pr-review-gate` is mandatory; Teach-review miss is not asked after the first automated engineer-review on a pipeline run; Pipeline finale runs only after miss settles.

## Pipeline order (full path)

1. Plan work finishes → skill `finish-plan` (thin HITL; review-surface checkout / `SetActiveBranch`; no Local Diff canvas).
2. Automated engineer-review (or `csp-multi-repo-supervisor`) → Needs clarification as today.
3. On a **pipeline** run: **do not** ask Teach-review miss after this automated report. Invoke skill `propose-commit`.
4. Full path: `update-docs`; if the tree is dirty again, residual `propose-commit` (no human-pr gate before commit).
5. Skill `create-pr`: push + open or reuse **draft** pull request(s).
6. Skill `human-pr-review-gate` — human looks at Files changed on each draft (Cursor pull request tab / GitHub).
7. Loop until green:
   - `approve-pr` → continue.
   - `comment` → apply via `csp-software-developer` → `propose-commit` when dirty → push to update the draft → re-run automated engineer-review (**no** miss) → `human-pr-review-gate` again.
8. Teach-review miss (`miss` / `project_secret` / `no_miss`).
9. Pipeline finale (`keep_draft` / `ready` / Jira variants).

```text
finish-plan (thin HITL)
    → engineer-review (no pipeline miss)
    → propose-commit → update-docs → residual propose-commit…
    → create-pr (draft)
    → human-pr-review-gate
         ├─ approve-pr → Teach-review miss → Pipeline finale
         └─ comment → fixes → propose-commit → push → engineer-review → human-pr-review-gate …
```

## Fast and issue paths

Same after automated engineer-review: `propose-commit` → `create-pr` draft → `human-pr-review-gate` → (Loop) → Teach-review miss → Pipeline finale. No `update-docs` unless the human asked.

## Manual reviews

Manual `/lgt-engineer-review` and `/lgt-pr-review` still ask Teach-review miss after the validated report. They do **not** auto-start `human-pr-review-gate`, `propose-commit`, or `create-pr` unless the human asks.

## Component behavior

### `engineer-review` / multi-repo supervisor (pipeline handoff)

- After a settled **pipeline** report: invoke `propose-commit` (then docs / `create-pr` per path). Do **not** ask Teach-review miss; do **not** invoke `local-diff-review-gate` or `human-pr-review-gate`.
- When `create-pr` reports Loop restart (`next_skill: engineer-review` after human `comment`): re-dispatch engineer-review, then return control so `create-pr` re-runs `human-pr-review-gate` (still no miss until `approve-pr`).

### `propose-commit`

- Preconditions: feature branch, settled engineer-review for this run, intentional file list. **No** human-pr or Local Diff gate before commit.
- Still never push or open a pull request.

### `human-pr-review-gate`

- Pipeline-only, after draft URLs exist, before Teach-review miss and Pipeline finale.
- Primary surface: Cursor / GitHub **Files changed** on the draft pull request after checkout + `SetActiveBranch`. No Local Diff Review plugin canvas; no Local Git Changes as the required surface.
- HITL tokens: `approve-pr` / `comment`.
- On `comment`: wait for chat notes; apply via `csp-software-developer` without opening a new pull request; return `next_skill: engineer-review` so the caller commits (if needed), pushes, re-reviews, and re-asks this gate.
- Green exit: `approve-pr` → return `next_skill: teach-review-miss` (caller asks miss, then Pipeline finale).
- Never commits, pushes, marks ready, or merges inside this gate.

### `create-pr`

- After draft exists: invoke `human-pr-review-gate` before Pipeline finale.
- Honor Loop: on `next_skill: engineer-review`, ensure dirty fixes go through `propose-commit`, push, re-dispatch engineer-review (no miss), then `human-pr-review-gate` again.
- On `next_skill: teach-review-miss`: ask Teach-review miss, then Pipeline finale.

### Docs and presets

Update diagrams and gate copy: `pipeline-flow.md` / `.html`, `hitl-choice` presets (**Human pull request review gate**, Teach-review miss “what comes next”, Propose commit, Pipeline finale), start-task full/fast/issue references, agents, README pointers.

### Harness

Contract tests lock: no pipeline Local Diff before propose-commit; create-pr order draft → human-pr-review-gate → miss → finale; engineer-review pipeline handoff skips miss; Loop returns `next_skill: engineer-review` until `approve-pr`.

## Edge cases

| Case | Behavior |
|------|----------|
| Clean tree before first propose-commit | Skip propose-commit quietly when nothing to commit; still create/reuse draft when branch is ahead |
| Multi-repo drafts | One draft at a time in `human-pr-review-gate`; any `comment` restarts the Loop for the pipeline handoff |
| Agent “tired of looping” | Forbidden — only human `approve-pr` or explicit stop ends Loop |
| Optional Local Diff Review plugin | Not part of the pipeline; manual use only if the human asks outside this gate |

## Rejected alternatives

- **Local Diff / Local Git Changes before propose-commit** — rejected: Cursor local change display is unreliable for the human walkthrough; draft Files changed is the required surface.
- **Teach-review miss immediately after automated engineer-review on pipeline** — rejected: miss belongs after the human has looked at the draft.
- **PR Review Canvas as the required surface** — rejected: use Cursor / GitHub Files changed only.
- **Moving automated engineer-review to after draft only** — rejected: automated review still cleans before commit; human look is after draft.
- **Numeric agent loop cap** — rejected: green exit is human-owned.

## Test plan

- Harness: assert `human-pr-review-gate` tokens and Loop; assert engineer-review pipeline skips miss then calls propose-commit; assert create-pr inserts human gate + miss before finale; assert propose-commit has no Local Diff precondition.
- Manual dogfood on a consumer: full or fast path through draft → human Files changed → comment Loop → approve-pr → miss → finale.
