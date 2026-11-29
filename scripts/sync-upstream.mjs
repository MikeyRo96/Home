#!/usr/bin/env node
// Syncs the vendored skill set from upstream JuliusBrussee/caveman and rewrites
// the provenance manifest.
//
//   node scripts/sync-upstream.mjs /path/to/caveman-clone
//   node scripts/sync-upstream.mjs --check /path/to/caveman-clone
//
// Whole skill directories are mirrored, so a file upstream adds inside a skill
// is picked up without editing this script. After syncing: npm run build &&
// npm test. A changed skill is a changed behavior — read the diff before commit.

import {
  readFileSync, writeFileSync, copyFileSync, existsSync, mkdirSync, readdirSync, statSync,
} from "node:fs";
import { createHash } from "node:crypto";
import { execFileSync } from "node:child_process";
import { join, dirname, relative } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const VENDOR = join(ROOT, "vendor/caveman");

// Skills mirrored in full. Add a name here to vendor a new upstream skill.
const SKILLS = [
  "caveman",
  "ultracave",
  "megacave",
  "caveman-commit",
  "caveman-review",
  "caveman-help",
  "caveman-stats",
  "cavecrew",
  "caveman-compress",
  "caveman-explore",
  "investigate-first",
  "surgical-patch",
  "verify-and-stop",
  "lean-build",
  "safe-refactor",
  "migration",
  "caveman-discover",
  "caveman-evidence-review",
  "caveman-learn",
  "caveman-manage",
  "caveman-optimize",
  "caveman-setup",
];

// Upstream legal files land under vendor/caveman/, never at the repository
// root: a root LICENSE would claim this whole repository is upstream's work.
const LEGAL = {
  "LICENSE": "vendor/caveman/LICENSE",
  "LICENSE-MIT": "vendor/caveman/LICENSE-MIT",
  "LICENSING.md": "vendor/caveman/LICENSING.md",
  "NOTICE": "vendor/caveman/NOTICE",
  "TRADEMARKS.md": "vendor/caveman/TRADEMARKS.md",
};

const EXTRA = [
  "skills/native/native-core.md",
  "agents/cavecrew-builder.md",
  "agents/cavecrew-investigator.md",
  "agents/cavecrew-reviewer.md",
  "skills/activation-rule.mjs",
];

// Upstream files that live elsewhere here. `scripts/build.mjs` imports the
// activation rule, so it sits with the other scripts.
const MOVED = {
  "skills/activation-rule.mjs": "scripts/activation-rule.mjs",
};

const [, , flagOrClone, maybeClone] = process.argv;
const checkOnly = flagOrClone === "--check";
const clone = checkOnly ? maybeClone : flagOrClone;

if (!clone || !existsSync(join(clone, "skills/caveman/SKILL.md"))) {
  console.error("usage: node scripts/sync-upstream.mjs [--check] /path/to/caveman-clone");
  process.exit(2);
}

const git = (args) =>
  execFileSync("git", ["-C", clone, ...args], { encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] }).trim();
const sha = git(["rev-parse", "HEAD"]);
const tag = (() => {
  try {
    return git(["describe", "--tags", "--abbrev=0"]);
  } catch {
    return "untagged";
  }
})();

// Every file inside the mirrored trees, as repo-relative paths.
function walk(relPath) {
  const full = join(clone, relPath);
  if (!existsSync(full)) {
    console.error(`MISSING upstream: ${relPath}`);
    process.exit(1);
  }
  const out = [];
  for (const name of readdirSync(full).sort()) {
    if (name === "__pycache__") continue;
    const child = join(relPath, name);
    if (statSync(join(clone, child)).isDirectory()) {
      if (name === "__pycache__") continue;
      out.push(...walk(child));
    } else {
      out.push(child);
    }
  }
  return out;
}

const files = [...SKILLS.map((s) => walk(`skills/${s}`)).flat(), ...EXTRA];

// Map upstream path -> destination. Only the legal files move.
const dest = (rel) => LEGAL[rel] ?? MOVED[rel] ?? rel;

const lines = ["# sha256  path in this repository (upstream path where it differs)"];
const changes = [];
const missing = [];

for (const rel of files) {
  const from = join(clone, rel);
  if (!existsSync(from)) {
    missing.push(rel);
    continue;
  }
  const to = dest(rel);
  const bytes = readFileSync(from);
  const before = existsSync(join(ROOT, to)) ? readFileSync(join(ROOT, to)) : null;
  if (!before || !before.equals(bytes)) changes.push(to);
  if (!checkOnly) {
    mkdirSync(dirname(join(ROOT, to)), { recursive: true });
    copyFileSync(from, join(ROOT, to));
  }
  lines.push(`${createHash("sha256").update(bytes).digest("hex")}  ${to}`);
}

if (missing.length) {
  console.error(`MISSING upstream file(s):\n  ${missing.join("\n  ")}`);
  process.exit(1);
}

// Files present here but no longer produced by this list are reported, not
// silently kept: a removed upstream skill must not linger and still load.
const manifestNow = readFileSync(join(VENDOR, "MANIFEST"), "utf8");
const known = new Set(
  manifestNow.split("\n").filter((l) => l && !l.startsWith("#"))
    .map((l) => l.trim().split(/\s+/)[1]),
);
// `lines` records destinations; the orphan check must compare against the
// upstream paths, or every renamed legal file looks orphaned.
const INV = Object.fromEntries(
  [...Object.entries(LEGAL), ...Object.entries(MOVED)].map(([from, to]) => [to, from]),
);
const produced = new Set(lines.slice(1).map((l) => {
  const d = l.trim().split(/\s+/)[1];
  return INV[d] ?? d;
}));
// Normalize the recorded paths through the inverse map too: a manifest written
// before a file was moved still names the old location.
const orphaned = [...known].filter((p) => p && !produced.has(INV[p] ?? p));

if (checkOnly) {
  const drift = changes.length;
  const report = [];
  if (drift) report.push(`${drift} file(s) differ from ${sha.slice(0, 12)} (${tag})`);
  if (orphaned.length) report.push(`orphaned: ${orphaned.join(", ")}`);
  if (report.length) {
    console.log(`DRIFT: ${report.join("; ")}`);
    process.exit(1);
  }
  console.log(`in sync with ${sha.slice(0, 12)} (${tag})`);
  process.exit(0);
}

writeFileSync(join(VENDOR, "MANIFEST"), `${lines.join("\n")}\n`);
writeFileSync(join(VENDOR, "UPSTREAM"), `${sha}\t${tag}\tApache-2.0\n`);

if (changes.length === 0) {
  console.log(`up to date at ${sha.slice(0, 12)} (${tag}), ${lines.length - 1} files`);
} else {
  console.log(`synced ${changes.length} changed file(s) from ${sha.slice(0, 12)} (${tag}):`);
  for (const c of changes) console.log(`  ${c}`);
  console.log("next: npm run build && npm test");
}
if (orphaned.length) {
  console.log(`no longer produced (still on disk, remove manually): ${orphaned.join(", ")}`);
}
