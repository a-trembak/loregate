# Local Diff protocol (not a pipeline gate)

Pipeline human look after draft is skill **`human-pr-review-gate`** (Cursor / GitHub Files changed on the draft). See `docs/superpowers/specs/2026-11-27-human-pr-review-after-draft-design.md`.

This file remains only so older links and optional **manual** Local Diff Review plugin use stay discoverable. Skill `finish-plan` and review-surface must **not** build a Local Diff canvas. Skill `propose-commit` must **not** require Local Diff. Do not invoke `local-diff-review-gate` — that skill was removed.
