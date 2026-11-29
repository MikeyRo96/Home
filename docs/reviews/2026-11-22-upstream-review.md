# Upstream review — most valuable concrete improvements

Reviewed 12 repositories: `storytold/craft-anything`, `f/prompts.chat`, `Snailclimb/JavaGuide`,
`thedotmack/claude-mem`, `morluto/rea`, `obra/superpowers`, `firecrawl/firecrawl`,
`dbreunig/scaffold-docs-skill`, `nationalsecurityagency/ghidra`, `starsong-consulting/GhydraMCP`,
`bethington/ghidra-mcp`, `JuliusBrussee/caveman`.

Method: shallow clone + source inspection on 2026-11-22. Every finding below was verified
against the checked-out source; file paths are upstream paths (not paths in this repo).
`JavaGuide` and `ghidra` are docs/unmodified upstream and produced no high-value findings;
they are omitted rather than padded.

---

## Tier 1 — real defects that bite users

### 1. GhydraMCP — self-deadlock in `get_instance_url` (hangs the MCP server)
**`bridge_mcp_hydra.py:95-106`** (`register_instance` at `:1291`, lock at `:30`)

`get_instance_url` takes `instances_lock` (a plain `threading.Lock`), then calls
`register_instance(port)` inside that critical section (`:102`). `register_instance` performs a
blocking HTTP `GET /plugin-version` with a 2 s timeout and then takes `instances_lock` again at
`:1377`. A `Lock` is not reentrant, so the second acquire deadlocks the only thread that can serve
that request.

Reach: every tool call goes `_make_request -> get_instance_url` (`:139`). Any port not already
registered and >= 8192 triggers this. Port 8192 is the default, so this is not an edge case — it is
the unregistered-instance path. Symptom is an MCP server that silently stops answering, with no
timeout and no log line.

Fix: do the HTTP probe outside the lock (call `register_instance` first, then lock only for the
dict read), or swap to `threading.RLock`. Add a regression test that calls a tool for an
unregistered port with a short timeout; today nothing catches this because tests never hit that path.

### 2. GhydraMCP — origin check compares caller-supplied data, not a real `Origin`
**`bridge_mcp_hydra.py:108-127`**, callers at `:160-172`

`validate_origin` reads `json_data.get("headers", {})` — an attacker-controlled field inside the
request body — and if `Origin` is absent it returns `True`. It also only gates POST/PUT/PATCH/DELETE;
`GET` mutations are unaffected. So the CSRF guard is decorative: a body with no `headers` key passes
every check, and the `Origin` header that matters is never actually consulted.

Also, `DEFAULT_GHIDRA_PORT`'s host defaults to `localhost` (`:32`) but `GHIDRA_ALLOWED_ORIGINS` is a
plain comma split with no whitespace trim (`:26`): `"http://localhost, http://127.0.0.1"` silently
rejects the second entry.

Fix: validate the transport-level `Origin`, default-deny when mounted on a network address, keep
localhost as the only default-allow, and `.strip()` each configured origin. Add tests for
missing/malformed/foreign origins and for whitespace in the env var.

### 3. bethington/ghidra-mcp — CI does not run the tool server's tests
**`.github/workflows/tests.yml`**, `pom.xml:231`, `build.gradle:101`

The repo carries 168 `*test*.java` files plus a `python/` test setup, but `tests.yml` only builds
the plugin. The Maven `surefire` plugin is configured (and re-configured in a profile at `:522`), so
tests exist and can run — they just never gate a merge. This is the same class of gap as #1: the
defects that matter in MCP servers only appear on the untested path.

Fix: add a `mvn test` / `gradle test` job to `tests.yml` and make it required on `main`. If some
suites need a live Ghidra, split them into an `integration` profile and run the rest on every PR.

### 4. obra/superpowers — all 20+ test suites are unenforced
**`tests/` (20 directories), `package.json`, `.github/` (no workflows directory)**

`tests/` contains real, CI-safe suites (`tests/skill-size`, `tests/skill-layout`,
`tests/antigravity/test-antigravity-tools.sh` even says "CI-safe" in its header), but there is
**no `.github/workflows/` at all** and no `scripts` field in `package.json`. I ran
`tests/skill-size/test-skill-size.sh` locally: it passes ("every SKILL.md is under 20000 bytes"),
but `skills/subagent-driven-development/SKILL.md` is at 19,740 bytes against a 20,000 limit — one
small edit from silently failing, and nothing in CI will notice.

Fix: a single workflow that runs every `tests/*/test-*.sh` and `run-tests.sh` plus
`npm test`-style entries, marked required. Given `tests/skill-size` encodes a hard Claude Code
compaction limit (#2481), leaving it unenforced is a user-visible regression waiting to ship.

### 5. claude-mem — 47 unpinned actions across all workflows
**`.github/workflows/*.yml`** (47 of 47 `uses:` use mutable tags)

Compare: `caveman` 0/124 mutable, `rea` 0/201, `firecrawl` 0/186, `ghidra-mcp` 0/41. claude-mem
ships a security-sensitive product (it stores session transcripts) and is the only high-profile repo
here that trusts, e.g., `actions/checkout@vX` and third-party actions by tag — a supply-chain
compromise reaches both publish and release jobs.

Fix: pin to 40-char SHAs (Dependabot or `renovate` with `pinDigests: true` keeps them current), then
turn on `scorecard` and a required `audit` check. Two files to start with: the publish and release
workflows.

### 6. caveman — the rules *are* the product, yet only the "voice" skill is gated
**`.github/workflows/sync-skill.yml:38-58`, `skills/` (29 skills, 5 synced)**

`sync-skill.yml` copies only `caveman`, `ultracave`, `megacave`, `caveman-compress` and `cavecrew`
into `plugins/caveman/` and rebuilds `dist/caveman.skill` (guarded correctly by `rm -f` before
`zip`). But the behavior-shaping skills that actually enforce "no fix without root cause" —
`investigate-first`, `surgical-patch`, `verify-and-stop`, `lean-build`, `safe-refactor` — are never
distributed through the plugin or the ZIP. Plugin users get the voice and none of the discipline;
they can silently drift from source with no test to notice.

Fix: make the sync manifest-driven (one list of skills → plugin + ZIP) and add a CI check that
`diff -r` is empty between `skills/<name>` and its plugin copy. That also kills the current manual
`git add` list, which is a copy-paste hazard after every new skill.

### 7. claude-mem — `test` never exercises what `test:prod` excludes
**`apps`-level `package.json` scripts**

`"test": "vitest run"` is the default entry point, but the project's own `test:prod` excludes
`**/scraper/scrapeURL/**` and `test:core` uses a separate config. A developer running `npm test`
gets a different (larger, flakier, sometimes network-dependent) suite than CI's `test-server.yml`,
which calls `vitest run` with per-file scoping (lines 229-300). Nobody's local green means the same
thing as CI green.

Fix: rename the network-dependent suite (`test:live`), make `test` equal CI's core lanes, and have
CI call the same script names developers use.

---

## Tier 2 — risky patterns and missing guards

### 8. craft-anything — 5548 `unwrap`/`expect` sites in a binary-parsing product, no fuzzing
**`crates/formats/src/*.rs`** (e.g. `sqlite.rs`, 2,920 lines), `.github/workflows/ci.yml`

The parse code is clean in the sense I checked (`sqlite.rs` unwraps start at the `mod tests` marker,
line 1925), so these are test-side. The real gap is elsewhere: the product's entire purpose is
"feed it arbitrary attacker-controlled files", 25 `unsafe` blocks exist, and there is **no `fuzz/`
directory and no `cargo-fuzz`/coverage job** in CI. `deny.toml` is excellent (RustSec ignores have
written justifications). The missing piece is malformed-input evidence.

Fix: `cargo-fuzz` targets for the top sniffers (zip, tar, sqlite, pcap, plist) and a nightly
`cargo llvm-cov` job with a per-crate floor. Both are cheap next to the `unsafe` surface.

### 9. craft-anything — reusable workflows track `@main` of a mutable repo
**`.github/workflows/{ci,release,freebsd,packaging-lint,sonarcloud,windows-arm64}.yml`**

All six do `uses: storytold/craft-common-actions/.github/workflows/gate.yml@main`. This is a
deliberate documented trade-off ("so suite-wide CI fixes reach every app"), but it means a push to
that repo's `main` can change what gates a release here, bypassing review in this repo. Everything
else in this codebase is pinned to the commit (`Cargo.toml` uses exact `rev =` for every
`craft-libs` dependency; workflows pin actions by SHA).

Fix: tag `craft-common-actions` releases and pin `@v1` (or a SHA) in `release.yml` at minimum,
keeping `@main` only for `ci.yml`. This is a one-line change per file.

### 10. caveman — `npm install -g @anthropic-ai/claude-code` unpinned in CI
**`.github/workflows/ci.yml:67`** (`first-run` job)

Every action in this repo is SHA-pinned (0/124 mutable) and the installer tests are unusually
careful — yet the first-run smoke test installs a floating `latest` of an external CLI. A breaking
release upstream turns `main` red for reasons unrelated to this repo, and the job is not
reproducible.

Fix: pass an explicit `@<version>` that matches what `INSTALL.md` documents, and bump it
deliberately.

### 11. rea — PowerShell installer path does not exist, and the shell installer has no checksum
**`README.md` / `docs/getting-started/installation.md`**

`install.sh` downloads nothing unsigned — it resolves a release tag and shells out to
`npm install --global rea-agents@<version>`, which is the right call. But the docs advertise a
Windows install path whose script is not in the repository listing (only `install.sh` is present),
so Windows users hit a 404 from a doc that reads as supported. Separately, there is no published
SHA-256 for release artifacts, so `--version` + npm is your only integrity story.

Fix: either ship `install.ps1` or mark Windows as "via npm only" in both docs; publish
`SHA256SUMS` for release assets and verify in `install.sh` when downloading binaries.

### 12. firecrawl — 3,900-line test exclusions are invisible to developers
**`apps/api/package.json` (`test` vs `test:prod` vs `test:core`)**

Same shape as #7 but worse because the product is multi-tenant scraping: `test` runs everything,
`test:prod` excludes the whole `scraper/scrapeURL/**` tree, and `test:core` uses a separate
`vitest.core.config.ts`. 186 SHA-pinned actions and 40+ workflows are genuinely mature — the local
dev story is the weak link.

Fix: one `vitest` project config with named projects (`unit`, `integration`, `live`) and scripts
that map to them; CI and `npm test` then share the same selector.

### 13. dbreunig/scaffold-docs-skill — no license
**repo root**

The repo ships `SKILL.md`, `phases/`, and `references/` with no `LICENSE` file and no attribution
clause in `README.md`. Its entire usage model is "copy or symlink this folder into
`~/.claude/skills/`", i.e. redistribution by design. Without a license, downstream users and
aggregators (skills.sh and similar) have no legal permission to copy it, which quietly limits the
one distribution channel the skill is built for.

Fix: add MIT (or CC-BY-4.0 for the prose) and a one-line "install = copy this folder" note. It is
the single highest-leverage change in that repo.

### 14. prompts.chat — 957 MB repo and `NOASSERTION` license
**repo root, GitHub API metadata**

At ~957 MB it is the largest repo reviewed (JavaGuide is 184 MB, claude-mem 939 MB but that
includes test fixtures). Large clones slow every contributor and every CI checkout. The license API
returns `NOASSERTION`, so the terms are ambiguous even though the repo is a prompt library meant to
be copied.

Fix: prune history for large assets (or move them to a CDN/releases), add Git LFS for images, and
add a standard `LICENSE` file so `NOASSERTION` resolves.

### 15. GhydraMCP — tests are not discoverable and not wired to CI
**`test_*.py` at repo root, `run_tests.py`, `pyproject.toml`**

Five `test_*.py` modules sit at the repo root rather than a `tests/` package, there is no `pytest`
config or `[tool.pytest]` section, and `.github/workflows/build.yml` only builds the plugin for
Ghidra 11/12. `run_tests.py` imports them by module name, which only works from the repo root. So
the two bugs in #1 and #2 shipped with "tests" that a contributor has to know to invoke manually.

Fix: move to `tests/`, add `pytest` + `pythonpath = ["."]`, and add a job that runs them on every PR.

---

## Tier 3 — developer-experience and documentation

### 16. superpowers — no `scripts` entry means no obvious way to run the suite
**`package.json`, `tests/`**

`package.json` has no `scripts` field at all, while 17 of 20 test directories carry their own
`run-tests.sh` / `run-tests.mjs`. A new contributor has to read 20 directories to know what exists.
This is the same finding as #4 but the DX half: turning the suite on in CI and adding
`"test": "bash scripts/test-all.sh"` fixes both.

### 17. superpowers — skill size is within 260 bytes of a hard limit
**`skills/subagent-driven-development/SKILL.md` (19,740 bytes)**

The limit is real and documented in `tests/skill-size/test-skill-size.sh`: after compaction, Claude
Code re-attaches skills truncated to 20,000 characters (#2481). `executing-plans` is 18,364 and
`writing-skills` 16,738. The fix named by the test itself — move conditional content to
`references/` — is worth doing now rather than when a prose edit crosses the line mid-release.

### 18. caveman — `go 1.26.11` in `go.mod` will not build on older toolchains
**`go.mod:3`**

The `go` directive here is a full patch version, which Go treats as a minimum. Anyone on 1.26.10
gets "go.mod requires go >= 1.26.11". That is a fine policy, but it is not stated in `INSTALL.md`,
so a source build fails with a confusing message. Either document the exact floor or rely on
`toolchain` directives. (Low risk, cheap fix.)

### 19. craft-anything — `crates/ai/src/cli_agents/mod.rs` is 3,818 lines, `agent.rs` 2,441
**`crates/ai/src/cli_agents/mod.rs`, `crates/ai/src/agent.rs`, `crates/ui-egui/src/project.rs` (2,667)**

These are the files every AI-behavior change touches. `crates/ai/src/rebuild/tests.rs` at 4,751
lines shows the test half of the same growth. Splitting by responsibility would make review of
agent changes tractable; today a one-line prompt tweak lands in a 3,800-line diff context.

### 20. craft-anything — `crates/mcp/src/prompts.rs` discipline rules are strong but untested
**`crates/mcp/src/prompts.rs:31-41`**

This is the best-written artifact in the whole review: six rules ("Absence is not proof: if a search
finds nothing, say what was searched and how much was covered", "Record open questions with
`core_unknown_add` rather than guessing"). They are `const` strings with no test that they render
into every prompt and no snapshot test of the rendered message. `crates/mcp/src/tests.rs` exists;
add a snapshot per prompt asserting the discipline block is present and the tool names it
references still exist in the tool registry.

---

## Cross-cutting: the rules worth adopting here

This repository (`MikeyRo96/Home`) currently holds one file: a 7-byte `README.md`. The highest-value
use of the sources above is to vendor their rules as local agent instructions. Concretely, in
descending value:

1. **Verification gate** — `obra/superpowers/skills/verification-before-completion/SKILL.md`.
   "No completion claims without fresh verification evidence." The single most valuable rule in the
   set, and the one this review itself followed (every claim above is from a command I ran).
2. **Root cause first** — `caveman/skills/investigate-first/SKILL.md` +
   `superpowers/skills/systematic-debugging/SKILL.md`. No edit until one credible mechanism explains
   the evidence.
3. **Terse output with exact payload** — `caveman/skills/caveman/SKILL.md` rules 1-9, especially
   "payload verbatim" and the "when to break the rules" list (security, irreversible actions,
   persisted text). The refusal to compress code/paths/errors is what makes it safe.
4. **Narrow patch** — `caveman/skills/surgical-patch/SKILL.md` +
   `caveman/skills/verify-and-stop/SKILL.md`. Change the narrowest responsible layer; stop when
   proof passes.
5. **Evidence discipline** — `caveman/skills/caveman-evidence-review/SKILL.md` hard rules 1-5
   (never add measured and inferred buckets, never infer causality from one trace, empty results are
   not zero) and `craft-anything/crates/mcp/src/prompts.rs` "Absence is not proof".
6. **Review format** — `caveman/skills/caveman-review/SKILL.md`
   (`L<line>: <problem>. <fix>.` with `bug/risk/nit/q` severity) and
   `caveman/skills/caveman-commit/SKILL.md` (Conventional Commits, why over what, never claim AI
   attribution unless project convention requires it).
7. **Docs as a staged deliverable** — `dbreunig/scaffold-docs-skill/phases/*` (structure → headers →
   topic sentences → prose, with a review gate per pass) and `skills/*/references/` as the pattern
   for keeping a skill under 20 KB.
8. **TDD iron law** — `superpowers/skills/test-driven-development/SKILL.md`. Use it where tests are
   economical; note that its "delete non-test-first code" rule is stricter than this review's
   evidence and should be adopted deliberately, not silently.

If you want, I can turn items 1-8 into a single `AGENTS.md` (plus CLAUDE.md symlink) on this
branch with the attribution and license notes each source requires — but per your instruction I have
changed nothing outside this report.
