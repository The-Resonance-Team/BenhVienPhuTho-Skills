#!/usr/bin/env node
/**
 * Upsert phong-vattu-quy-trinh eval cases into evals/evals.json.
 *
 * evals.json stays the harness source of truth (CONTEXT.md); this script
 * regenerates the quy-trinh block from evals/phong-vattu-quy-trinh-flow.js
 * so masks/steps are edited in ONE place. Idempotent: re-running replaces
 * only the quy-trinh cases (matched by id prefix), keeps everything else.
 *
 * Usage: node scripts/sync-quy-trinh-evals.js   (writes evals/evals.json)
 * Verify: node scripts/run-evals.js             (structural check)
 */

const fs = require("node:fs");
const path = require("node:path");
const { buildCases } = require("../evals/phong-vattu-quy-trinh-flow.js");

const EVALS_FILE = path.join(__dirname, "..", "evals", "evals.json");
const PREFIX = "phong-vattu-quy-trinh-";

const data = JSON.parse(fs.readFileSync(EVALS_FILE, "utf8"));
const evals = Array.isArray(data) ? data : data.evals;
if (!Array.isArray(evals)) {
  console.error("evals.json: expected an array or { evals: [...] }");
  process.exit(1);
}

const fresh = buildCases();
const kept = evals.filter((c) => !String(c.id || "").startsWith(PREFIX));
const merged = [...kept, ...fresh];

const out = Array.isArray(data) ? merged : { ...data, evals: merged };
fs.writeFileSync(EVALS_FILE, JSON.stringify(out, null, 2) + "\n");
console.log(`sync: ${kept.length} kept + ${fresh.length} quy-trinh cases -> ${merged.length} total`);
