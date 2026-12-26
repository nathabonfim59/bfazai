#!/usr/bin/env bash
# Installs Blood on a machine of GitHub's, Linux or macOS, and puts it into the PATH of the next steps.
# On Linux also the compiler it needs, and the programs named after it.
set -euo pipefail
v=0.0.23; b=https://github.com/anomalyco/blood/releases/download/v$v
case "$(uname -s) $(uname -m)" in
  "Linux x86_64") a=linux-x86_64;; "Linux aarch64") a=linux-arm64;; "Darwin arm64") a=macos-arm64;;
  *) echo "Blood has no build for $(uname -sm)" >&2; exit 1;;
esac
a=blood-$v-$a.tar.gz
mkdir -p "$RUNNER_TEMP/dl" "$HOME/blood"; cd "$RUNNER_TEMP/dl"
curl -fsSL --retry 3 "$b/$a" -o "$a"; curl -fsSL --retry 3 "$b/SHA256SUMS.txt" -o SHA256SUMS.txt
grep "  $a\$" SHA256SUMS.txt | shasum -a 256 -c -
tar -xzf "$a" -C "$HOME/blood"; echo "$HOME/blood" >> "$GITHUB_PATH"
if [ "$(uname -s)" = Linux ]; then
  sudo apt-get update -q; sudo apt-get install -qy clang-19 lld-19 llvm-19 zstd "$@"
  echo BLOOD_CC=clang-19 >> "$GITHUB_ENV"
fi
