# The second half of a build for Windows: links what scripts/windows-objects.sh made. Needs LLVM and
# the C++ build tools. From ttb. Usage: scripts/windows-link.ps1 OBJECTS-FOLDER OUT-FOLDER [arm64]
param([string]$objects, [string]$out, [string]$cpu = 'x86_64')
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $out | Out-Null
$list = Join-Path (Resolve-Path $objects) 'objects.rsp'
$names = Get-ChildItem $objects | Where-Object Extension -in '.obj', '.res' | ForEach-Object { '"' + $_.FullName.Replace('\', '/') + '"' }
[System.IO.File]::WriteAllText($list, ($names -join "`n"))
$libs = 'kernel32 synchronization bcrypt ws2_32 ntdll winmm user32 gdi32 shell32 imm32 dwmapi shcore shlwapi advapi32 ole32 oleaut32 uiautomationcore legacy_stdio_definitions libcmt libvcruntime ucrt'.Split(' ') | ForEach-Object { "-l$_" }
$flags = "--target=$(if ($cpu -eq 'arm64') { 'aarch64' } else { 'x86_64' })-pc-windows-msvc", '-fms-runtime-lib=static', '-fuse-ld=lld', '-Wl,/Brepro', '-Wl,/NODEFAULTLIB:libucrt', '-Wl,/NODEFAULTLIB:msvcrt', '-Wl,/STACK:8388608', '-Wl,/OPT:REF', '-Wl,/OPT:SAFEICF', '-Wl,/DEBUG:NONE', '-Wl,/MANIFEST:NO'
# One for terminals, and one that shows no console.
& clang @flags '-Wl,/SUBSYSTEM:CONSOLE' -o "$out/bfazai.exe" "@$list" @libs
if ($LASTEXITCODE) { throw 'linking bfazai.exe failed' }
& clang @flags '-Wl,/SUBSYSTEM:WINDOWS' '-Wl,/ENTRY:mainCRTStartup' -o "$out/bfazaiw.exe" "@$list" @libs
if ($LASTEXITCODE) { throw 'linking bfazaiw.exe failed' }
# The C library is part of Windows, but the compiler's own isn't, so it has to be inside.
$asks = & llvm-readobj --coff-imports "$out/bfazai.exe" | Select-String 'Name: .*\.dll' | ForEach-Object { $_.ToString().Trim().Substring(6) } | Sort-Object -Unique
"It uses $($asks -join ' ')"; if ($asks -match 'vcruntime|msvcp') { throw 'it needs the redistributable' }
