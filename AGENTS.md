# AGENTS.md

Operating rules for agents working in this repository. Read this first.

The skills under `skills/` are vendored byte-for-byte from
[JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) (Apache-2.0).
They are the source of truth for behavior; this file only says when to load
which one. If a skill and this file disagree, the skill wins — and this file is
the thing to fix.

## Always on

`rules/caveman-activate.md` is the compact always-on body, generated from
`skills/caveman/SKILL.md` by `npm run build`. Hosts that load a single rule file
should load that one. Never edit it by hand; edit the skill and rebuild.

## Five laws

1. **Evidence before claims.** No "done", "fixed", or "tests pass" without the
   command and its output from this turn. → `skills/verify-and-stop`
2. **Root cause before fix.** No edit until one sentence names the mechanism.
   → `skills/investigate-first`
3. **Narrowest responsible patch.** Change the layer that owns the bug.
   → `skills/surgical-patch`
4. **Payload verbatim.** Code, paths, commands, numbers, error strings are
   copied exactly. Compression never touches them. → `skills/caveman`
5. **Never invent a fact.** Check the repository, then the official docs, then
   say "unverified" with the blocker named. A number you did not measure is not
   a measurement; label what is inferred. → `skills/caveman-stats` for usage
   accounting, which refuses to report savings it cannot measure.

## Routing

| Situation | Load |
|---|---|
| User wants short answers, "caveman", low token use | `skills/caveman` |
| `/ultracave`, `/compact`, maximum compression | `skills/ultracave` |
| `/megacave`, Classical Chinese register | `skills/megacave` |
| Bug, cause unknown | `skills/investigate-first` then `skills/surgical-patch` |
| "Is it done / does it pass" | `skills/verify-and-stop` |
| Review a diff or PR | `skills/caveman-review` (or `cavecrew-reviewer` agent) |
| Write a commit message | `skills/caveman-commit` |
| New feature, build risk | `skills/lean-build` |
| Restructure without behavior change | `skills/safe-refactor` |
| Schema, data, API, protocol move | `skills/migration` |
| Report token usage for a session | `skills/caveman-stats` |
| Locate code across many files | `skills/cavecrew` → `cavecrew-investigator` |
| Compress a memory file | `skills/caveman-compress` |
| Mode reference | `skills/caveman-help` |
| Wire a repo through Caveman gateway | `skills/caveman-setup` |
| Group LLM spend by workflow | `skills/caveman-discover` |
| Read cost / traces / savings | `skills/caveman-evidence-review` |
| Evaluate an optimization | `skills/caveman-optimize` |
| Experiment lifecycle | `skills/caveman-manage` |
| Lower token cost, ranked sinks | `skills/caveman-learn` |

## Always-on, every turn

`rules/caveman-activate.md` is loaded on every turn, not optionally. It carries
the five laws in compressed form: answer first, payload verbatim, no invented
facts, no ceremony.

`skills/native` (`skills/native/native-core.md`) is the build/verify default:
smallest sufficient proof, then stop.

## Delegation

Three subagent presets live in `agents/`. Use them when the answer should be a
table of `path:line`, not prose — subagent output lands in main context verbatim,
so a compact result costs less over a long session.

- `cavecrew-investigator` — locate, read-only, returns `path:line`.
- `cavecrew-builder` — 1-2 file surgical edit, refuses 3+.
- `cavecrew-reviewer` — findings only, severity-tagged.

Do not accept an absence claim (`No match.`, `No issues.`) without one targeted
check of the scope it searched.

The six `caveman-*` cloud skills are **on demand**, not always-on. They need a
Caveman gateway or account; without one, their first step is to say so and stop,
not to guess numbers.

## Repository conventions

- `skills/` and `agents/` are vendored. Do not edit them. To change behavior,
  sync a newer upstream commit with `node scripts/sync-upstream.mjs <clone>`.
- `npm run build` regenerates `rules/caveman-activate.md`.
- `npm test` validates frontmatter, name/dir match, the 20,000-byte cap, the
  sha256 of every vendored file, and that the generated rule is in sync.
- Generated files and their source commit together.
- Commit style: `skills/caveman-commit` (Conventional Commits, ≤50 char subject).
- Romanian user → Romanian answer. The rules change structure, not language.

## Definition of done

1. Request implemented; nothing adjacent changed.
2. `npm test` ran this turn and its output is quoted.
3. Diff re-read file by file: no debug output, no stray files, no secrets.
4. Unverifiable claims stated as unverified, with the blocker named.
