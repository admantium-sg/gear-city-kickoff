#!/usr/bin/env bash
# The checks of the repository: the repository holds the kickoff of the
# challenge, so its README has to be there and every local file it names has to
# exist. The gate of the repository is this script.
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

echo "OK: the README of the challenge is there and its references resolve"
