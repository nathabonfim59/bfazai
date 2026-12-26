#!/usr/bin/env bash
# What the Mac this runs on lets a program of the terminal do. Changes nothing.
sw_vers; uname -m
cat > "${TMPDIR:-/tmp}/probe.swift" <<'S'
import AppKit
print("screen recording", CGPreflightScreenCaptureAccess())
print("accessibility", AXIsProcessTrusted())
print("input monitoring", CGPreflightListenEventAccess(), "posting", CGPreflightPostEventAccess())
for s in NSScreen.screens { print("screen", s.localizedName, s.frame, s.backingScaleFactor) }
for n in ["CGDisplayCreateImage", "CGWindowListCreateImage", "CGWindowListCopyWindowInfo", "_AXUIElementGetWindow", "CGEventTapCreate"] {
    print(n, dlsym(UnsafeMutableRawPointer(bitPattern: -2), n) != nil)
}
S
swiftc -o "${TMPDIR:-/tmp}/probe" "${TMPDIR:-/tmp}/probe.swift" 2>&1 | grep error: ; "${TMPDIR:-/tmp}/probe"
exit 0
