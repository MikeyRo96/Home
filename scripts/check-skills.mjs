#!/usr/bin/env node
// Validates the vendored skill set: frontmatter, name/dir match, size limits,
// verbatim provenance, and that generated files still match their source.
//
// Exits 1 with a list of failures. Prints one PASS line otherwise.

import { readdirSync, readFileSync, statSync, existsSync } from "node:fs";
import { createHash } from "node:crypto";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { activationRule } from "./activation-rule.mjs";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const SKILLS = join(ROOT, "skills");
const LIMIT = 20_000;
const UPSTREAM_SHA = readFileSync(join(ROOT, "vendor/caveman/UPSTREAM"), "utf8").trim().split(/\s+/)[0];

const failures = [];
const fail = (where, msg) => failures.push(`${where}: ${msg}`);

// Top-level frontmatter keys, parsed line by line. A key starts at column 0;
// indented lines continue the key above. A single multiline regex mis-parses the
// last key when it has no successor.
function parseFrontmatter(raw) {
  const close = /\n---[ \t]*\n/.exec(raw.slice(4));
  if (!close) return null;
  const fields = new Map();
  fields.closeEnd = close.index + close[0].length;
  let current = null;
  for (const line of raw.slice(4, 4 + close.index).split("\n")) {
    if (line.trim() === "") continue;
    const top = /^([A-Za-z_][\w-]*):\s*(.*)$/.exec(line);
    if (top) {
      current = top[1];
      fields.set(current, top[2].trim());
    } else if (current && /^\s+\S/.test(line)) {
      fields.set(current, `${fields.get(current)} ${line.trim()}`.trim());
    }
  }
  return fields;
}

// Every skill directory, including upstream's vendored ones.
const dirs = readdirSync(SKILLS, { withFileTypes: true })
  .filter((e) => e.isDirectory() && e.name !== "native" && e.name !== "generated")
  .map((e) => e.name)
  .sort();

if (dirs.length === 0) {
  console.error("FAIL: no skills found under skills/");
  process.exit(1);
}

const manifestHashes = new Map(
  readFileSync(join(ROOT, "vendor/caveman/MANIFEST"), "utf8")
    .split("\n")
    .filter((l) => l && !l.startsWith("#"))
    .map((l) => {
      const [hash, path] = l.trim().split(/\s+/);
      return [path, hash];
    }),
);
const attribution = readFileSync(join(ROOT, "docs/ATTRIBUTION.md"), "utf8");

const seen = new Map();

for (const dir of dirs) {
  const file = join(SKILLS, dir, "SKILL.md");
  const where = `skills/${dir}/SKILL.md`;

  if (!existsSync(file)) {
    fail(where, "missing SKILL.md");
    continue;
  }
  const raw = readFileSync(file, "utf8");
  const size = statSync(file).size;
  if (size >= LIMIT) fail(where, `${size} bytes >= ${LIMIT} limit`);
  if (!raw.startsWith("---\n")) {
    fail(where, "missing YAML frontmatter at byte 0");
    continue;
  }

  const fm = parseFrontmatter(raw);
  if (!fm) {
    fail(where, "frontmatter not closed by a `---` line");
    continue;
  }

  const name = fm.get("name");
  const description = fm.get("description");
  if (!name) fail(where, "frontmatter missing `name`");
  if (!description) fail(where, "frontmatter missing `description`");
  if (name && name !== dir) fail(where, `name "${name}" != directory "${dir}"`);
  if (name) {
    if (seen.has(name)) fail(where, `duplicate name "${name}" also in ${seen.get(name)}`);
    else seen.set(name, where);
  }
  if (/\bTODO\b|\bFIXME\b/.test(raw)) fail(where, "contains TODO/FIXME");

  const body = raw.slice(4 + fm.closeEnd);
  if (body.trim().length < 80) fail(where, "body too short to be a skill");

  // Provenance: a vendored file must hash to the value recorded for the
  // upstream commit. A local file must name its source in docs/ATTRIBUTION.md.
  const rel = `skills/${dir}/SKILL.md`;
  if (manifestHashes.get(rel) === undefined && !attribution.includes(`\`${dir}\``)) {
    fail(where, "not in vendor/caveman/MANIFEST nor docs/ATTRIBUTION.md");
  }
}

// Every manifest entry must exist and hash exactly. This covers the SKILL.md
// files, the compressor scripts, and the vendored legal texts alike: a manifest
// that is only spot-checked protects nothing.
let checkedHashes = 0;
for (const [rel, expected] of manifestHashes) {
  const full = join(ROOT, rel);
  if (!existsSync(full)) {
    fail(rel, "in MANIFEST but missing on disk");
    continue;
  }
  const actual = createHash("sha256").update(readFileSync(full)).digest("hex");
  if (actual !== expected) {
    fail(rel, `hash ${actual.slice(0, 12)} != manifest ${expected.slice(0, 12)} (edited after vendoring)`);
  }
  checkedHashes += 1;
}

// Generated file must match a fresh derivation from skills/caveman/SKILL.md.
const rulePath = join(ROOT, "rules/caveman-activate.md");
const expected = activationRule(readFileSync(join(SKILLS, "caveman/SKILL.md"), "utf8"));
if (!existsSync(rulePath)) fail("rules/caveman-activate.md", "missing generated rule");
else if (readFileSync(rulePath, "utf8") !== expected) {
  fail("rules/caveman-activate.md", "drifted from skills/caveman/SKILL.md; run `npm run build`");
}

// Agent files: only the three cavecrew presets, each with frontmatter.
const agentDir = join(ROOT, "agents");
if (existsSync(agentDir)) {
  const agents = readdirSync(agentDir).filter((f) => f.endsWith(".md")).sort();
  const wanted = [
    "cavecrew-builder.md",
    "cavecrew-investigator.md",
    "cavecrew-reviewer.md",
  ];
  if (JSON.stringify(agents) !== JSON.stringify(wanted)) {
    fail("agents/", `expected exactly ${wanted.join(", ")}, found ${agents.join(", ") || "none"}`);
  }
  for (const a of agents) {
    const src = readFileSync(join(agentDir, a), "utf8");
    if (!src.startsWith("---\n")) fail(`agents/${a}`, "missing frontmatter");
    if (!/^name:\s*\S+/m.test(src.slice(0, 400))) fail(`agents/${a}`, "missing name");
  }
}

// Every `skills/<name>` and `agents/<name>.md` path named in the docs must exist.
const docFiles = ["AGENTS.md", "CLAUDE.md", "README.md", "docs/ATTRIBUTION.md"];
for (const doc of docFiles) {
  const full = join(ROOT, doc);
  if (!existsSync(full)) {
    fail(doc, "missing");
    continue;
  }
  const text = readFileSync(full, "utf8");
  for (const m of text.matchAll(/`(skills\/[a-z0-9-]+|agents\/[a-z0-9-]+\.md)`/g)) {
    if (!existsSync(join(ROOT, m[1]))) fail(doc, `references missing path ${m[1]}`);
  }
}

if (failures.length) {
  console.error(`FAIL: ${failures.length} problem(s)`);
  for (const f of failures) console.error(`  ${f}`);
  process.exit(1);
}

console.log(`PASS: ${dirs.length} skills · ${checkedHashes} vendored files match manifest · upstream ${UPSTREAM_SHA.slice(0, 12)} · rule in sync`);
