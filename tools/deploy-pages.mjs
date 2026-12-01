#!/usr/bin/env node
// Publishes build/web to the gh-pages branch of origin, which GitHub Pages serves.
// Export first: node tools/export-web.mjs
//
//   node tools/deploy-pages.mjs              publish
//   node tools/deploy-pages.mjs --dry-run D  write the site to folder D instead (for testing)
//
// Browsers may keep GitHub Pages files for 10 minutes, so a file with a fixed name can stay stale
// after a deploy, and a stale engine mixed with a new one does not start. Each deploy therefore
// names the engine files (engine-<hash>.js/.wasm/.audio*.js) and the game package
// (index-<hash>.pck) after their contents and points index.html at them, so a fresh page always
// gets a matching set. Recent versions stay on the branch, so a page that is still cached keeps
// loading the build it was made for.

import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { cpSync, existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const KEEP_PACKS = 5;
const KEEP_ENGINES = 3;
// The engine files Godot's web export writes, all named after the executable ("index").
const ENGINE_SUFFIXES = [".js", ".wasm", ".audio.worklet.js", ".audio.position.worklet.js"];
// Files of deploys made before engine files had hashed names. They are never touched, so a page
// cached from back then still finds a matching engine.
const LEGACY = ["index.js", "index.wasm", "index.audio.worklet.js", "index.audio.position.worklet.js", "index.pck"];

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const build = join(root, "build", "web");
const dryRunAt = process.argv.indexOf("--dry-run");
const dryRunDir = dryRunAt >= 0 ? resolve(process.argv[dryRunAt + 1] || "site-preview") : null;

if (!existsSync(join(build, "index.html")) || !existsSync(join(build, "index.pck"))) {
  console.error("No build/web/index.html or index.pck. Run node tools/export-web.mjs first.");
  process.exit(1);
}

const git = (args, cwd = root) => execFileSync("git", args, { cwd, encoding: "utf8" }).trim();
const hash = (...buffers) => {
  const h = createHash("sha256");
  for (const b of buffers) h.update(b);
  return h.digest("hex").slice(0, 10);
};

const packName = `index-${hash(readFileSync(join(build, "index.pck")))}.pck`;
const engineName = `engine-${hash(...ENGINE_SUFFIXES.map((s) => readFileSync(join(build, "index" + s))))}`;

function readManifest(dir, name) {
  const path = join(dir, name);
  return existsSync(path) ? readFileSync(path, "utf8").split("\n").filter(Boolean) : [];
}

// Lays the new build into dir, keeping recent packages and engines already there.
function writeSite(dir) {
  const packs = [packName, ...readManifest(dir, "packs.txt").filter((p) => p !== packName)].slice(0, KEEP_PACKS);
  const engines = [engineName, ...readManifest(dir, "engines.txt").filter((e) => e !== engineName)].slice(0, KEEP_ENGINES);
  const keep = new Set([...packs, ...engines.flatMap((e) => ENGINE_SUFFIXES.map((s) => e + s)), ...LEGACY]);
  for (const file of readdirSync(dir)) {
    if (file !== ".git" && !keep.has(file)) rmSync(join(dir, file), { recursive: true, force: true });
  }
  for (const file of readdirSync(build)) {
    if (file.endsWith(".import") || file === ".gdignore" || LEGACY.includes(file)) continue;
    cpSync(join(build, file), join(dir, file));
  }
  cpSync(join(build, "index.pck"), join(dir, packName));
  for (const s of ENGINE_SUFFIXES) cpSync(join(build, "index" + s), join(dir, engineName + s));

  // Point the page at the named files (Godot's web loader reads executable, mainPack, fileSizes).
  let html = readFileSync(join(build, "index.html"), "utf8");
  const swaps = [
    ['<script src="index.js"></script>', `<script src="${engineName}.js"></script>`],
    ['"executable":"index"', `"executable":"${engineName}"`],
    ['"index.pck":', `"${packName}":`],
    ['"index.wasm":', `"${engineName}.wasm":`],
    ["const GODOT_CONFIG = {", `const GODOT_CONFIG = {"mainPack":"${packName}",`],
  ];
  for (const [from, to] of swaps) {
    if (!html.includes(from)) throw new Error(`index.html has no ${from} to rename`);
    html = html.replace(from, to);
  }
  writeFileSync(join(dir, "index.html"), html);
  writeFileSync(join(dir, "packs.txt"), packs.join("\n") + "\n");
  writeFileSync(join(dir, "engines.txt"), engines.join("\n") + "\n");
  // Stop GitHub Pages from running Jekyll over the build.
  writeFileSync(join(dir, ".nojekyll"), "");
}

if (dryRunDir) {
  // Old files are pruned from the folder, so only ever write into an empty one or an earlier preview.
  if (existsSync(dryRunDir) && readdirSync(dryRunDir).length > 0 && !existsSync(join(dryRunDir, "packs.txt"))) {
    console.error(`${dryRunDir} is not empty and not an earlier preview; pick an empty folder.`);
    process.exit(1);
  }
  mkdirSync(dryRunDir, { recursive: true });
  writeSite(dryRunDir);
  console.log(`Wrote the site to ${dryRunDir} (${engineName}, ${packName}).`);
  process.exit(0);
}

const origin = git(["remote", "get-url", "origin"]);
const commit = git(["rev-parse", "--short", "HEAD"]);
const work = mkdtempSync(join(tmpdir(), "gh-pages-"));
try {
  // Start from the published branch to keep recent versions; fall back to a fresh one.
  let fresh = false;
  try {
    git(["clone", "-q", "--depth", "1", "--branch", "gh-pages", origin, work], root);
  } catch {
    git(["init", "-q", "-b", "gh-pages"], work);
    fresh = true;
  }
  writeSite(work);
  git(["add", "-A"], work);
  if (git(["status", "--porcelain"], work) === "") {
    console.log("Nothing changed; the live build is already this one.");
  } else {
    git(["commit", "-q", "-m", `Deploy ${commit} (${engineName}, ${packName})`], work);
    git(["push", "-q", ...(fresh ? ["--force"] : []), origin, "gh-pages"], work);
    console.log(`Deployed build of ${commit} to gh-pages as ${engineName} + ${packName}.`);
  }
} finally {
  rmSync(work, { recursive: true, force: true });
}
