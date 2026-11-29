# CLAUDE.md

This file is a pointer. The rules live in one place.

Read [`AGENTS.md`](./AGENTS.md), then load the skill for the task from `skills/`.

Always-on body: [`rules/caveman-activate.md`](./rules/caveman-activate.md) —
generated from `skills/caveman/SKILL.md`; do not edit by hand.

Most-used entry points:

- Terse voice → `skills/caveman`, `skills/ultracave`, `skills/megacave`
- Bugs → `skills/investigate-first`, `skills/surgical-patch`
- Verification → `skills/verify-and-stop`
- Review / commits → `skills/caveman-review`, `skills/caveman-commit`
- Build / refactor / migrate → `skills/lean-build`, `skills/safe-refactor`,
  `skills/migration`
- Token accounting → `skills/caveman-stats`
- Caveman Cloud (gateway, spend, experiments) → `skills/caveman-setup`,
  `skills/caveman-discover`, `skills/caveman-evidence-review`,
  `skills/caveman-optimize`, `skills/caveman-manage`, `skills/caveman-learn`

`skills/` and `agents/` are vendored from JuliusBrussee/caveman and must stay
byte-identical. Run `npm test` before claiming anything works.
