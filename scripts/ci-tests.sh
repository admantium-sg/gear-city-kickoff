#!/usr/bin/env bash
set -uo pipefail

cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

failed=0

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

[ -s README.md ] || { echo "FAIL: README.md is missing"; failed=1; }
grep -q '^# ' README.md || { echo "FAIL: README.md has no title"; failed=1; }

node <<'NODE' || failed=1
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

shopt -s nullglob
pages=(*.html)
shopt -u nullglob

if [ ${#pages[@]} -eq 0 ]; then
  [ "$failed" -eq 0 ] && echo "OK: the repository holds no page — the README of the challenge is there and its references resolve"
  exit "$failed"
fi

for page in "${pages[@]}"; do
  awk '/<script type="module">/{f=1;next} /<\/script>/{f=0} f' "$page" > "$tmp/app.mjs"
  [ -s "$tmp/app.mjs" ] || { echo "FAIL: the module script of $page is empty"; failed=1; }
  node --check "$tmp/app.mjs" || { echo "FAIL: the module script of $page does not parse"; failed=1; }

  node - "$page" <<'NODE' || failed=1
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

[ "$failed" -eq 0 ] && echo "OK: the README of the challenge is there, its references resolve and every page parses"

exit "$failed"
