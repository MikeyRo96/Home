# Attribution

## Vendored from JuliusBrussee/caveman (Apache-2.0)

Every file in `skills/` and `agents/` is a byte-for-byte copy of the upstream
project. Nothing was reworded, trimmed, or "improved" — behavior that was
reviewed upstream stays byte-identical here. `vendor/caveman/MANIFEST` records a
sha256 per file and `npm test` fails if any byte drifts.

Upstream: https://github.com/JuliusBrussee/caveman
Recorded commit: `vendor/caveman/UPSTREAM`
License texts: `licenses/Apache-2.0.txt`, `licenses/MIT-caveman-pre-3.0.txt`
Upstream notices: `vendor/caveman/NOTICE`, `vendor/caveman/TRADEMARKS.md`

Vendored skills:

| Skill | What it enforces |
|---|---|
| `caveman` | Terse voice; payload verbatim; ceremony removed |
| `ultracave` | Maximum compression; fragments; one fact once |
| `megacave` | Same, in Classical Chinese |
| `caveman-commit` | Conventional Commits, why over what |
| `caveman-review` | `L<line>: <problem>. <fix>.` |
| `caveman-help` | Mode reference card |
| `caveman-stats` | Token accounting without invented savings |
| `cavecrew` | When to delegate to the three subagent presets |
| `caveman-compress` | Compress memory files, keep a backup, refuse secrets |
| `caveman-explore` | Read-only locator returning path:line only |
| `investigate-first` | No edit until a mechanism is named |
| `surgical-patch` | Narrowest responsible layer |
| `verify-and-stop` | Smallest sufficient proof, then stop |
| `lean-build` | Acceptance and non-goals before building |
| `safe-refactor` | Verification brackets structural edits |
| `migration` | Reversible, compatibility-safe transitions |
| `native-core` | The always-on build/verify default |

## Written here

| Path | What | License |
|---|---|---|
| `scripts/build.mjs` | Regenerates the activation rule | same as this repo |
| `scripts/check-skills.mjs` | Validator and drift gate | same as this repo |
| `scripts/sync-upstream.mjs` | Re-vendors from a local clone | same as this repo |
| `AGENTS.md`, `CLAUDE.md`, `README.md` | Routing and entry points | same as this repo |

`scripts/activation-rule.mjs` is upstream's `skills/activation-rule.mjs`,
vendored unchanged and moved only. Upstream calls it from `skills/compile.mjs`;
here `scripts/build.mjs` calls it. `vendor/caveman/MANIFEST` records its hash.

## Not adopted

Upstream skills that require the `caveman` CLI or Caveman Cloud are **not**
vendored: `caveman-setup`, `caveman-learn`, `caveman-manage`, `caveman-optimize`,
`caveman-discover`, `caveman-evidence-review`. They document commands
(`caveman wrap`, `caveman learn`, `caveman cloud ...`, `caveman_*` MCP tools) that
do not exist here, so loading them would be misleading. Add them only together
with the CLI.

`dbreunig/scaffold-docs-skill` publishes **no license file**. Its documentation
workflow was read for the review in `docs/reviews/` but no text was copied and
no file from it lives here. Do not vendor it until it has a license.

`obra/superpowers` (MIT) informed the earlier rules draft. After this change
those skills were replaced by caveman's byte-identical equivalents
(`investigate-first`, `surgical-patch`, `verify-and-stop`) and by upstream's
own `native-core`; no superpowers text remains in this repository.
