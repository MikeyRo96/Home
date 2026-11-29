#!/usr/bin/env node
// Regenerates the always-on activation rule from skills/caveman/SKILL.md.
// Upstream derives this same rule in skills/activation-rule.mjs and embeds it
// into every host's rule file; here the only target is rules/caveman-activate.md.

import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { activationRule } from "./activation-rule.mjs";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const source = join(ROOT, "skills/caveman/SKILL.md");
const target = join(ROOT, "rules/caveman-activate.md");

const rule = activationRule(readFileSync(source, "utf8"));
mkdirSync(dirname(target), { recursive: true });
writeFileSync(target, rule);
console.log(`wrote ${target} (${Buffer.byteLength(rule)} bytes)`);
