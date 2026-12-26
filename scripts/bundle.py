#!/usr/bin/env python3
"""Writes plugin/bundled.blood: the prelude and the plugins that come with bfazai, as text in the
program. Run it after changing plugin/*.lua, plugins/ or docs/plugins-api.md. With --check it only says whether it is current."""
import pathlib, sys

root = pathlib.Path(__file__).resolve().parent.parent
def quoted(text):
    out = text.replace("\\", "\\\\").replace('"', '\\"').replace("$", "$$").replace("\t", "\\t").replace("\r", "\\r")
    return '"' + out.replace("\n", "\\n") + '"'

lines = ["/// Written by scripts/bundle.py from plugin/*.lua, plugins/ and docs/plugins-api.md. Don't edit it here.", "namespace bfazai.plugin", ""]
for f in sorted((root / "plugin").glob("*.lua")):
    lines += [f"pub const {f.stem.upper()}: str = {quoted(f.read_text())}", ""]
lines += ["/// docs/plugins-api.md, for the agent.", f"pub const GUIDE: str = {quoted((root / 'docs/plugins-api.md').read_text())}", ""]
files = [f for f in sorted((root / "plugins").rglob("*")) if f.is_file() and "testdata" not in f.parts]
lines += [f"/// The files of the plugins that come with bfazai, as folder/name and text.",
          f"pub const BUNDLED: [(str, str); {len(files)}] = ["]
lines += [f'    ("{f.relative_to(root / "plugins").as_posix()}", {quoted(f.read_text())}),' for f in files] + ["]", ""]
text, out = "\n".join(lines), root / "plugin/bundled.blood"
if "--check" in sys.argv:
    sys.exit(0 if out.exists() and out.read_text() == text else "plugin/bundled.blood is old: run scripts/bundle.py")
out.write_text(text)
