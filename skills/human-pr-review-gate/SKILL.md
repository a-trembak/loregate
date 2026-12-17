---
name: human-pr-review-gate
description: >-
  Pipeline-only HITL after draft pull request(s): human looks at Cursor / GitHub
  Files changed on each draft, approve-pr or comment, never marks ready or merges.
  Use from create-pr after draft URLs exist and before Teach-review miss / Pipeline
  finale. No Local Diff canvas.
disable-model-invocation: true
---

# Human pull request review gate

Human look at **draft** pull request Files changed before Teach-review miss and Pipeline finale. **Primary surface:** Cursor pull request / merge-base tab and GitHub **Files changed** after checkout + `SetActiveBranch`. Do **not** require Local Git Changes. Do **not** open the Local Diff Review plugin canvas.

Implements `docs/superpowers/specs/2026-11-27-human-pr-review-after-draft-design.md`.

## When to Use

- **Pipeline path only**, from skill `create-pr`, after each changed repo has an open **draft** pull request URL.
- Required before Teach-review miss and Pipeline finale on `/lgt-start-task` (full), `/lgt-start-task --fast`, and `/lgt-start-issue-task`.
- **Not** for manual `/lgt-engineer-review` / `/lgt-pr-review` / bare `/lgt-multi-review` unless the human explicitly asks.
- **Not** before `propose-commit` — commits happen earlier; this gate reviews the draft that already exists.

## Preconditions

- Git repo roots from `repo_branch_map` (or the current root).
- At least one open draft pull request URL collected this run (`repo → PR URL`).
- Session tool **`SetActiveBranch`** available when possible (same idea as skill `finish-plan` reference `review-surface`).

## Steps (per draft repo)

Inputs: `repo_branch_map` (ordered) and `repo → PR URL` map from `create-pr`.

For **each** repo in map order that has a draft URL:

1. **Focus that repo only.** Prefer session tool `move_agent_to_root` into that repo's absolute root. Review **one draft at a time**.

2. **Surface — Files changed on the draft:**
   1. Check out the feature branch in the folder the human has open (same rules as `review-surface`).
   2. Call **`SetActiveBranch`** with that absolute root and branch name so Cursor can show the pull request / merge-base change set.
   3. Tell the human in plain words to open **Files changed** on the draft pull request (Cursor pull request tab or GitHub) using the collected URL — **not** Local Git Changes as the required surface, **not** a Local Diff canvas.
   4. Do **not** run `build-canvas.mjs` / skill `review-local-diff`.

3. **Ask HITL** via skill **`hitl-choice`** preset **Human pull request review gate** (AskQuestion required):

   | id | meaning |
   |----|---------|
   | `approve-pr` | Draft look is fine; leave this repo and continue |
   | `comment` | Human will send change notes in this chat |

4. On **`approve-pr`:** run-log note `approve-pr`; next repo. When all repos done with only `approve-pr` → return `next_skill: teach-review-miss`.

5. On **`comment`:**
   1. Wait in this thread for free-text notes (path + what to change; line numbers when the human gives them).
   2. Do not poll canvas files. End the turn; wait for the human’s reply here.
   3. When notes arrive, dispatch nested Task `csp-software-developer` with a brief from each path / line / body plus global notes. Wait for it to return. Do **not** `git commit`, push, mark ready, or merge inside this gate.
   4. Run-log note `comment`.
   5. **Return immediately** to the caller with `next_skill: engineer-review` (pipeline Loop). Do **not** ask `approve-pr` / `comment` again in this turn. Do **not** invoke Teach-review miss or Pipeline finale.

6. After all repos without a Loop return: return `next_skill: teach-review-miss` so the caller asks Teach-review miss, then Pipeline finale.

## Run-log

When `invocation_id` is known: `scripts/pipeline-run-log.sh append --root <project> --invocation <invocation_id> [--plan <path>] --stage human-pr-review --note "<approve-pr|comment>"`. Once the plan path is known, always pass `--plan`. Missing helper or missing `invocation_id` → one-sentence skip.

## Hard rules

- Never commit, push, mark ready (`gh pr ready`), or merge inside this gate.
- Never replace engineer-review Findings, `propose-commit`, Teach-review miss, or Pipeline finale.
- Never skip this gate on a pipeline draft by jumping to Pipeline finale or Teach-review miss without `approve-pr`.
- Never require Local Git Changes or the Local Diff Review plugin canvas.
- Never vendor the Local Diff plugin skill body into this repository.
- Manual engineer-review does not auto-start this gate.
- Never continue to Teach-review miss or Pipeline finale after applying change notes; always return `next_skill: engineer-review`.
- Never use a second-comment “then continue” shortcut; Loop ends only on human `approve-pr` (or explicit human stop in chat).

## Output

```
next_skill: teach-review-miss | engineer-review
repo_branch_map: …
pr_urls: …
```
