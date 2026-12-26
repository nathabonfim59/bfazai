#!/usr/bin/env python3
"""Writes what Windows shows of the program: its icon, its version and what it may use.
Usage: scripts/windows-resource.py OUT.res"""
import pathlib, re, struct, sys

root = pathlib.Path(__file__).resolve().parent.parent
version = re.search(r'pub const VERSION: str = "([\d.]+)"', (root / "core.blood").read_text()).group(1)
numbers = ([int(n) for n in version.split(".")] + [0, 0, 0])[:4]

MANIFEST = f"""<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0">
  <assemblyIdentity type="win32" name="bfazai" version="{'.'.join(map(str, numbers))}"/>
  <trustInfo xmlns="urn:schemas-microsoft-com:asm.v3"><security><requestedPrivileges>
    <requestedExecutionLevel level="asInvoker" uiAccess="false"/>
  </requestedPrivileges></security></trustInfo>
  <compatibility xmlns="urn:schemas-microsoft-com:compatibility.v1"><application>
    <supportedOS Id="{{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}}"/>
  </application></compatibility>
  <application xmlns="urn:schemas-microsoft-com:asm.v3"><windowsSettings>
    <dpiAwareness xmlns="http://schemas.microsoft.com/SMI/2016/WindowsSettings">PerMonitorV2</dpiAwareness>
    <longPathAware xmlns="http://schemas.microsoft.com/SMI/2016/WindowsSettings">true</longPathAware>
  </windowsSettings></application>
  <dependency><dependentAssembly>
    <assemblyIdentity type="win32" name="Microsoft.Windows.Common-Controls" version="6.0.0.0" processorArchitecture="*" publicKeyToken="6595b64144ccf1df" language="*"/>
  </dependentAssembly></dependency>
</assembly>
"""


def padded(b):
    return b + bytes(-len(b) % 4)


def entry(kind, name, data, flags=0x30, language=0x409):
    head = struct.pack("<HHHH", 0xFFFF, kind, 0xFFFF, name) + struct.pack("<IHHII", 0, flags, language, 0, 0)
    return padded(struct.pack("<II", len(data), len(head) + 8) + head + data)


def block(key, value=b"", text=False, kids=b""):
    """One node of the version tree: its size, that of its value, what that is, its name."""
    head = padded(bytes(6) + key.encode("utf-16le") + b"\0\0")
    body = padded(head + value) + kids if kids else head + value
    return padded(struct.pack("<HHH", len(body), len(value) // 2 if text else len(value), 1 if text else 0) + body[6:])


def words(key, value):
    return block(key, value.encode("utf-16le") + b"\0\0", True)


def version_info():
    high, low = numbers[0] << 16 | numbers[1], numbers[2] << 16 | numbers[3]
    fixed = struct.pack("<13I", 0xFEEF04BD, 0x10000, high, low, high, low, 0x3F, 0, 0x40004, 1, 0, 0, 0)
    texts = {"FileDescription": "bfazai", "ProductName": "bfazai", "InternalName": "bfazai", "FileVersion": version, "ProductVersion": version}
    strings = block("040904b0", text=True, kids=b"".join(words(k, v) for k, v in texts.items()))
    return block("VS_VERSION_INFO", fixed, kids=block("StringFileInfo", text=True, kids=strings) + block("VarFileInfo", text=True, kids=block("Translation", struct.pack("<HH", 0x409, 1200))))


out = struct.pack("<IIHHHHIHHII", 0, 32, 0xFFFF, 0, 0xFFFF, 0, 0, 0, 0, 0, 0)
group = b""
sizes = [16, 24, 32, 48, 64, 128, 256]
for i, n in enumerate(sizes, 1):
    png = (root / f"design/logo/final/{n}.png").read_bytes()
    assert png[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II", png[16:24]) == (n, n)
    out += entry(3, i, png, 0x1010)
    group += struct.pack("<BBBBHHIH", n % 256, n % 256, 0, 0, 1, 32, len(png), i)
out += entry(14, 1, struct.pack("<HHH", 0, 1, len(sizes)) + group, 0x1030)
out += entry(16, 1, version_info())
out += entry(24, 1, MANIFEST.encode())
pathlib.Path(sys.argv[1]).write_bytes(out)
