#!/usr/bin/env bash
# The checks of the repository: the README of the challenge has to be there and
# every local file it names has to exist, and every page of the repository has
# to parse and every local file it names has to exist. A repository without a
# page has nothing to parse — the ci-gate is green.
# The ci-gate of the repository is this script.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

fail() { echo "FAIL: $*" >&2; exit 1; }

[ -s README.md ] || fail "README.md is missing"
grep -q '^# ' README.md || fail "README.md has no title"

# Every local file the README names has to exist.
node <<'NODE' || fail "README.md names a missing file"
const fs = require("node:fs");
const readme = fs.readFileSync("README.md", "utf8");
for (const [, ref] of readme.matchAll(/\]\(([^)]+)\)/g)) {
  if (/^(https?:|mailto:|#)/.test(ref)) continue;
  const path = ref.split("#")[0];
  if (path && !fs.existsSync(path)) {
    console.error(`README.md names the missing file ${path}`);
    process.exit(1);
  }
}
NODE

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

shopt -s nullglob
pages=(*.html)
shopt -u nullglob

if [ ${#pages[@]} -eq 0 ]; then
  echo "OK: the repository holds no page — the README of the challenge is there and its references resolve"
  exit 0
fi

for page in "${pages[@]}"; do
  # The inline module script of the page has to parse as an ES module.
  awk '/<script type="module">/{f=1;next} /<\/script>/{f=0} f' "$page" > "$tmp/app.mjs"
  [ -s "$tmp/app.mjs" ] || fail "the module script of $page is empty"
  node --check "$tmp/app.mjs" || fail "the module script of $page does not parse"

  # The import map of the page has to be valid JSON, has to map three and every
  # local file it names has to exist.
  node - "$page" <<'NODE' || fail "the import map or a reference of $page is broken"
const fs = require("node:fs");
const page = process.argv[2];
const html = fs.readFileSync(page, "utf8");

const map = html.match(/<script type="importmap">([\s\S]*?)<\/script>/);
if (!map) {
  console.error(`the page ${page} has no import map`);
  process.exit(1);
}
const imports = JSON.parse(map[1]).imports || {};
if (!imports.three) {
  console.error(`the import map of ${page} does not map three`);
  process.exit(1);
}

const local = (ref) => ref.startsWith("./") || ref.startsWith("../");
for (const target of Object.values(imports)) {
  if (local(target) && !fs.existsSync(target)) {
    console.error(`the import map of ${page} names the missing file ${target}`);
    process.exit(1);
  }
}
for (const [, ref] of html.matchAll(/(?:src|href)="([^"]+)"/g)) {
  if (/^(https?:|data:|#|mailto:)/.test(ref)) continue;
  if (!fs.existsSync(ref)) {
    console.error(`the page ${page} names the missing file ${ref}`);
    process.exit(1);
  }
}
NODE
done

echo "OK: the README of the challenge is there, its references resolve and every page parses"
