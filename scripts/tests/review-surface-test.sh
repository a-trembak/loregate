#!/usr/bin/env bash
# Contract: review-surface is branch checkout before thin HITL that starts
# engineer-review; human draft look is human-pr-review-gate inside create-pr.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=lib-assert.sh
source "$(dirname "$0")/lib-assert.sh"
fail=0

assert_file() {
  local path="$1"
  if [[ ! -f "$ROOT/$path" ]]; then
    echo "FAIL missing file: $path" >&2
    fail=1
  else
    echo "OK   file $path"
  fi
}

assert_grep() {
  local name="$1" path="$2" pattern="$3"
  if grep -E -q "$pattern" "$ROOT/$path"; then
    echo "OK   $name"
  else
    echo "FAIL $name: /$pattern/ not in $path" >&2
    fail=1
  fi
}

assert_no_grep() {
  local name="$1" path="$2" pattern="$3"
  if grep -E -q "$pattern" "$ROOT/$path"; then
    echo "FAIL $name: /$pattern/ unexpectedly in $path" >&2
    fail=1
  else
    echo "OK   $name"
  fi
}

assert_file "skills/finish-plan/references/review-surface.md"
assert_file "skills/finish-plan/references/local-diff-review.md"
assert_file "skills/finish-plan/SKILL.md"
assert_file "commands/lgt-finish-plan.md"
assert_file "skills/create-pr/SKILL.md"
assert_file "skills/human-pr-review-gate/SKILL.md"
assert_file "skills/software-developer/references/branch-setup.md"

assert_grep finish_skill_ref "skills/finish-plan/SKILL.md" "review-surface.md"
assert_grep finish_skill_before_hitl "skills/finish-plan/SKILL.md" "Apply review-surface"
assert_grep finish_cmd_ref "commands/lgt-finish-plan.md" "review-surface.md"
assert_grep finish_reask "skills/finish-plan/SKILL.md" "re-run review-surface"
assert_grep finish_then_engineer "skills/finish-plan/SKILL.md" "csp-engineer-reviewer"
assert_no_grep finish_no_surface_create "skills/finish-plan/SKILL.md" "mode:surface"

# finish-plan must NOT build Local Diff canvas before engineer-review
assert_no_grep finish_no_canvas_build "skills/finish-plan/SKILL.md" "review-local-diff|build-canvas"
assert_grep finish_thin_prompt "skills/finish-plan/SKILL.md" "start engineer-review|After you answer, engineer-review"
assert_grep finish_fixes_typed "skills/finish-plan/SKILL.md" "fixes"
assert_no_grep finish_no_outbound_canvas "skills/finish-plan/SKILL.md" "local-diff-review/comments"

assert_grep surface_set_active "skills/finish-plan/references/review-surface.md" "SetActiveBranch"
assert_grep surface_checkout "skills/finish-plan/references/review-surface.md" "git( -C.*)? checkout"
assert_grep surface_open_folder "skills/finish-plan/references/review-surface.md" "open folder|workspace folder|human has open"
assert_grep surface_not_worktree "skills/finish-plan/references/review-surface.md" "worktree"
assert_grep surface_every_repo "skills/finish-plan/references/review-surface.md" "every.*repo|each.*repo"
assert_grep surface_intermediate "skills/finish-plan/references/review-surface.md" "intermediate|does not end the pipeline|not the pipeline finale"
assert_grep surface_then_engineer "skills/finish-plan/references/review-surface.md" "engineer-review"
assert_grep surface_create_pr_later "skills/finish-plan/references/review-surface.md" "create-pr"
assert_grep surface_human_pr "skills/finish-plan/references/review-surface.md" "human-pr-review-gate"
assert_no_grep surface_no_mode "skills/finish-plan/references/review-surface.md" "mode:surface"
assert_grep surface_forbid_gh_create "skills/finish-plan/references/review-surface.md" "not.*gh pr create"
assert_grep surface_never_finale "skills/finish-plan/references/review-surface.md" "Do not ask Pipeline finale|do not ask Pipeline finale|Never ask Pipeline finale"
assert_grep surface_uncommitted "skills/finish-plan/references/review-surface.md" "git status|uncommitted|working tree"
assert_grep surface_no_placeholder "skills/finish-plan/references/review-surface.md" "placeholder commit|Do not.*placeholder"
assert_grep surface_propose "skills/finish-plan/references/review-surface.md" "propose-commit"
assert_grep surface_never_vendor "skills/finish-plan/references/review-surface.md" "Never vendor|do not vendor"

assert_no_grep surface_no_prefer_canvas "skills/finish-plan/references/review-surface.md" "Prefer Local Diff Review canvas|prefer Local Diff Review canvas"
assert_grep surface_no_canvas_before_er "skills/finish-plan/references/review-surface.md" "Do not.*Local Diff|not.*build.*canvas|human-pr-review-gate"

assert_grep local_diff_points_human "skills/finish-plan/references/local-diff-review.md" "human-pr-review-gate"
assert_grep local_diff_not_pipeline "skills/finish-plan/references/local-diff-review.md" "not a pipeline gate|Do not invoke \`local-diff-review-gate\`"

assert_no_grep create_pr_no_surface "skills/create-pr/SKILL.md" "mode:surface"
assert_grep create_pr_human "skills/create-pr/SKILL.md" "human-pr-review-gate"
assert_grep create_pr_owns_draft "skills/create-pr/SKILL.md" "draft"

assert_grep branch_set_active "skills/software-developer/references/branch-setup.md" "SetActiveBranch"
assert_grep branch_open_folder "skills/software-developer/references/branch-setup.md" "human has open|open workspace folder"
assert_no_grep branch_no_draft_pr "skills/software-developer/references/branch-setup.md" "draft pull request"

assert_grep rule_surface "rules/after-plan-review-gate.mdc" "review-surface|SetActiveBranch"
assert_no_grep rule_no_canvas_before "rules/after-plan-review-gate.mdc" "Local Diff Review when available|prefer.*local-diff-review.md for uncommitted"
assert_grep rule_thin "rules/after-plan-review-gate.mdc" "engineer-review starts after you answer|start engineer-review"
assert_grep hook_surface "hooks/post-plan-review-gate.sh" "review-surface|SetActiveBranch"
assert_no_grep hook_no_canvas "hooks/post-plan-review-gate.sh" "review-local-diff|Local Diff Review canvas"
assert_grep_start_task start_task_surface "review-surface|SetActiveBranch"
assert_grep_start_task start_task_human_pr "human-pr-review-gate"
assert_grep hitl_human_pr "skills/hitl-choice/references/presets.md" "Human pull request review gate|approve-pr"
assert_grep readme_surface "README.md" "review-surface|SetActiveBranch"
assert_grep readme_human_pr "README.md" "human-pr-review-gate"
assert_grep flow_md_surface "docs/superpowers/pipeline-flow.md" "SetActiveBranch|review-surface"
assert_grep flow_md_human_pr "docs/superpowers/pipeline-flow.md" "human-pr-review-gate"
assert_grep flow_html_surface "docs/superpowers/pipeline-flow.html" "SetActiveBranch|review-surface"
assert_grep flow_html_human_pr "docs/superpowers/pipeline-flow.html" "human-pr-review-gate"

if [[ "$fail" -ne 0 ]]; then
  echo "SOME TESTS FAILED" >&2
  exit 1
fi
echo "ALL PASS"
