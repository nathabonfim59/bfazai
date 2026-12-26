# Packs a release build on Windows: a zip that runs from any folder, and its checksum.
# Usage: scripts/package-win.ps1 BIN-FOLDER OUT-FOLDER [arm64]
param([string]$bin, [string]$out, [string]$cpu = 'x86_64')
$ErrorActionPreference = 'Stop'
$v = (& "$bin/bfazai.exe" --version).Split(' ')[1]; if (!$v) { throw 'it has no version' }
$name = "bfazai-$v-windows-$cpu"; $work = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName()); $d = "$work/$name"
New-Item -ItemType Directory -Force "$d/extension", $out | Out-Null
Copy-Item "$bin/bfazai.exe", "$bin/bfazaiw.exe", LICENSE, README.md $d
Get-ChildItem extension -File | Where-Object Name -NotLike '*test*' | Copy-Item -Destination "$d/extension"
$zip = Join-Path (Resolve-Path $out) "$name.zip"; Remove-Item $zip -ErrorAction Ignore
& "$env:SystemRoot/System32/tar.exe" -a -cf $zip -C $work $name; if ($LASTEXITCODE) { throw 'packing failed' }
Remove-Item -Recurse $work
"$((Get-FileHash $zip -Algorithm SHA256).Hash.ToLower())  $name.zip`n" | Set-Content -NoNewline (Join-Path $out SHA256SUMS)
Get-Content (Join-Path $out SHA256SUMS)
