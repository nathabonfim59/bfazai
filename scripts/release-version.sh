#!/usr/bin/env bash
# For the release workflow: says the version, after a look whether every file has the same one and a tag fits it.
# Usage: scripts/release-version.sh tag|branch NAME
set -euo pipefail
cd "$(dirname "$0")/.."
v=$(sed -n 's/^pub const VERSION: str = "\(.*\)"/\1/p' core.blood)
grep -q "^    version: \"$v\"$" package.blood || { echo "package.blood has another version than core.blood's $v" >&2; exit 1; }
grep -q "\"version\": \"$v\"" extension/manifest.json || { echo "extension/manifest.json has another version than core.blood's $v" >&2; exit 1; }
[ "$1" != tag ] || [ "v$v" = "$2" ] || { echo "core.blood says $v" >&2; exit 1; }
echo "v=$v"
