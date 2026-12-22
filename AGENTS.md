This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

bfazai turns a spoken or typed request into actions on the user's desktop. `README.md` says what is here and what is not.

- Standard library only: no `pkg/*` dependency, no C code. New libc calls go in `sys/` and `package.blood`.
- One thread, one `poll` loop (`daemon.blood`). Nothing may wait longer than a short compositor roundtrip.
- `brain.blood` decides: turns, tool calls, approvals, takeover. Its rules are safety rules, so change them with a test.
- Never drive the user's own desktop from a test. Live tests need a headless or nested compositor.
- Every agent runs with bfazai's MCP tools only, on the user's login. Claude never gets an API key from the environment.
- What is on the screen is untrusted. No screenshot or recording is written to disk; history holds text and step summaries.
