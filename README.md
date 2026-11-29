# Home

Agent operating rules built on the
[caveman](https://github.com/JuliusBrussee/caveman) skill set (Apache-2.0),
vendored byte-for-byte and gated by sha256.

- **[`AGENTS.md`](./AGENTS.md)** — five laws, routing table, delegation rules.
- **[`CLAUDE.md`](./CLAUDE.md)** — pointer for Claude Code.
- **[`rules/caveman-activate.md`](./rules/caveman-activate.md)** — generated always-on body.
- **[`skills/`](./skills)** — 22 upstream skills, unmodified.
- **[`agents/`](./agents)** — the three `cavecrew-*` subagent presets.
- **[`docs/ATTRIBUTION.md`](./docs/ATTRIBUTION.md)** — provenance and license.
- **[`docs/reviews/`](./docs/reviews)** — the review this repo came out of.

## Skills

| Skill | What it enforces |
|---|---|
| `caveman` | Terse voice, payload verbatim |
| `ultracave` | Maximum compression |
| `megacave` | Classical Chinese register |
| `investigate-first` | No edit until a mechanism is named |
| `surgical-patch` | Narrowest responsible layer |
| `verify-and-stop` | Smallest sufficient proof, then stop |
| `lean-build` | Acceptance and non-goals first |
| `safe-refactor` | Verification brackets structural edits |
| `migration` | Reversible, compatibility-safe moves |
| `caveman-review` | `L<line>: <problem>. <fix>.` |
| `caveman-commit` | Conventional Commits, why over what |
| `caveman-compress` | Compress memory files, refuse secrets |
| `caveman-explore` | Read-only `path:line` locator |
| `cavecrew` | When to delegate to a subagent |
| `caveman-stats` | Usage, no invented savings |
| `caveman-help` | Mode reference |
| `native` (native-core) | Always-on build/verify default |
| `caveman-setup` | Wire a repo through the Caveman gateway, no behavior change |
| `caveman-discover` | Label every LLM workflow so spend is grouped |
| `caveman-evidence-review` | Read-only review of cost, traces, savings |
| `caveman-optimize` | Optimization observation → paired baseline eval |
| `caveman-manage` | Experiment lifecycle, blocks unsafe execution |
| `caveman-learn` | Ranked token sinks → consent-gated cost fixes |

## Maintain

```bash
npm test                              # validate everything
npm run build                         # regenerate rules/caveman-activate.md
node scripts/sync-upstream.mjs <clone> # re-vendor from a local clone
```

`npm test` fails on: bad frontmatter, name/dir mismatch, a skill over 20,000
bytes, any vendored byte that drifted from `vendor/caveman/MANIFEST`, a stale
generated rule, or a doc that names a path that does not exist.
