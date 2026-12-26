#!/usr/bin/env bash
# Installs Blood on a machine of GitHub's and puts it into the PATH of the next steps.
set -eu
v=0.0.23; a=blood-$v-macos-arm64.tar.gz; b=https://github.com/anomalyco/blood/releases/download/v$v
mkdir -p "$RUNNER_TEMP/dl" "$HOME/blood" && cd "$RUNNER_TEMP/dl"
curl -fsSL "$b/$a" -o "$a"; curl -fsSL "$b/SHA256SUMS.txt" -o SHA256SUMS.txt
grep "  $a\$" SHA256SUMS.txt | shasum -a 256 -c -
tar -xzf "$a" -C "$HOME/blood"; echo "$HOME/blood" >> "$GITHUB_PATH"
