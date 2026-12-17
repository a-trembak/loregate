#!/usr/bin/env bash
# Contract: pipeline human-pr-review-gate after draft; propose-commit never opens draft.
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
  if grep -E -q "$pattern" "$ROOT/$path" 2>/dev/null; then
    echo "OK   $name"
  else
    echo "FAIL $name: /$pattern/ not in $path" >&2
    fail=1
  fi
}

assert_no_grep() {
  local name="$1" path="$2" pattern="$3"
  if grep -E -q "$pattern" "$ROOT/$path" 2>/dev/null; then
    echo "FAIL $name: /$pattern/ unexpectedly in $path" >&2
    fail=1
  else
    echo "OK   $name"
  fi
}

assert_grep_start_task() {
  local name="$1" pattern="$2"
  if grep -E -q "$pattern" "$ROOT/commands/references/lgt-start-task-full.md" "$ROOT/commands/references/lgt-start-task-fast.md" 2>/dev/null; then
    echo "OK   $name"
  else
    echo "FAIL $name: /$pattern/ not in start-task refs" >&2
    fail=1
  fi
}

assert_file "skills/human-pr-review-gate/SKILL.md"
assert_file "skills/engineer-review/SKILL.md"
assert_file "skills/create-pr/SKILL.md"
assert_file "skills/propose-commit/SKILL.md"
assert_file "skills/hitl-choice/references/presets.md"
assert_file "agents/csp-engineer-reviewer.md"
if [[ -f "$ROOT/skills/local-diff-review-gate/SKILL.md" ]]; then
  echo "FAIL retired skill still present: skills/local-diff-review-gate/SKILL.md" >&2
  fail=1
else
  echo "OK   local-diff-review-gate removed"
fi

assert_grep gate_name "skills/human-pr-review-gate/SKILL.md" "^name: human-pr-review-gate$"
assert_grep gate_approve "skills/human-pr-review-gate/SKILL.md" "approve-pr"
assert_grep gate_comment "skills/human-pr-review-gate/SKILL.md" "comment"
assert_grep gate_files "skills/human-pr-review-gate/SKILL.md" "Files changed"
assert_grep gate_set_active "skills/human-pr-review-gate/SKILL.md" "SetActiveBranch"
assert_grep gate_no_canvas "skills/human-pr-review-gate/SKILL.md" "Do \\*\\*not\\*\\*|not.*Local Diff|never.*canvas"
assert_grep gate_after_draft "skills/human-pr-review-gate/SKILL.md" "draft"
assert_grep gate_loop "skills/human-pr-review-gate/SKILL.md" "next_skill: engineer-review"
assert_grep gate_green "skills/human-pr-review-gate/SKILL.md" "next_skill: teach-review-miss"
assert_grep gate_apply_dev "skills/human-pr-review-gate/SKILL.md" "csp-software-developer"
assert_grep gate_run_log "skills/human-pr-review-gate/SKILL.md" "stage human-pr-review"

assert_grep create_human "skills/create-pr/SKILL.md" "human-pr-review-gate"
assert_grep create_miss "skills/create-pr/SKILL.md" "Teach-review miss"
assert_grep create_order "skills/create-pr/SKILL.md" "human-pr-review-gate.*Teach-review miss|Teach-review miss.*Pipeline finale"
assert_grep create_loop "skills/create-pr/SKILL.md" "next_skill: engineer-review"

assert_grep er_no_pipeline_miss "skills/engineer-review/SKILL.md" "do not.*ask Teach-review miss|Do \\*\\*not\\*\\* ask Teach-review miss"
assert_grep er_propose "skills/engineer-review/SKILL.md" "propose-commit"
assert_grep er_create "skills/engineer-review/SKILL.md" "create-pr|human-pr-review-gate"
assert_grep agent_propose "agents/csp-engineer-reviewer.md" "propose-commit"
assert_grep multi_propose "agents/csp-multi-repo-supervisor.md" "propose-commit|human-pr-review-gate"

assert_grep propose_never_draft "skills/propose-commit/SKILL.md" "never.*draft|Never.*draft|Never.*gh pr create"
assert_no_grep propose_no_local_pre "skills/propose-commit/SKILL.md" "local-diff-review-gate"
assert_grep propose_after_draft_look "skills/propose-commit/SKILL.md" "human draft look is \\*\\*after\\*\\*|after \`create-pr\`|Never require skill \`human-pr-review-gate\`"

assert_grep hitl_preset "skills/hitl-choice/references/presets.md" "Human pull request review gate"
assert_grep hitl_approve_pr "skills/hitl-choice/references/presets.md" "approve-pr"
assert_grep hitl_miss_after "skills/hitl-choice/references/presets.md" "human-pr-review-gate.*approve-pr|after.*approve-pr"
assert_grep rule_tokens "rules/hitl-askquestion.mdc" "approve-pr"

assert_grep_start_task start_full "human-pr-review-gate"
assert_grep_start_task start_fast "human-pr-review-gate"
assert_grep start_issue "commands/lgt-start-issue-task.md" "human-pr-review-gate"

assert_grep flow_md "docs/superpowers/pipeline-flow.md" "human-pr-review-gate"
assert_grep flow_md_never_draft "docs/superpowers/pipeline-flow.md" "never.*open a draft|never draft|Never.*draft"
assert_grep flow_html "docs/superpowers/pipeline-flow.html" "human-pr-review-gate"
assert_grep readme "README.md" "human-pr-review-gate"
assert_grep design "docs/superpowers/specs/2026-11-27-human-pr-review-after-draft-design.md" "human-pr-review-gate"

assert_grep gate_loop_return "skills/human-pr-review-gate/SKILL.md" "next_skill: engineer-review"
assert_no_grep gate_no_second_continue "skills/human-pr-review-gate/SKILL.md" "second answer is \`comment\` again.*continue"

if [[ "$fail" -ne 0 ]]; then
  echo "SOME TESTS FAILED" >&2
  exit 1
fi
echo "ALL PASS"
