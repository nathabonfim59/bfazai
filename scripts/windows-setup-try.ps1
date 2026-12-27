# Installs a setup.exe on this machine, starts bfazai, updates it while it runs and removes it again.
# Only for a machine that nobody uses. Usage: scripts/windows-setup-try.ps1 SETUP.exe VERSION
param([string]$setup, [string]$version)
$ErrorActionPreference = 'Stop'
if (!$env:CI) { throw 'only for a machine that nobody uses: set CI=1 if this is one' }
$dir = "$env:LOCALAPPDATA\Programs\bfazai"; $run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$entry = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\bfazai'; $script:bad = 0
function Check($what, $ok) { if ($ok) { "ok   $what" } else { "FAIL $what"; $script:bad = 1 } }
function Start-AndWait($exe, $with) { $p = Start-Process $exe $with -PassThru; if (!$p.WaitForExit(60000)) { $p.Kill(); throw "$exe hangs" }; $p.ExitCode }
function Ours { @(Get-Process bfazai, bfazaiw -ErrorAction Ignore | Where-Object Path -Like "$dir\*") }

Check 'it installs' ((Start-AndWait $setup '/S') -eq 0)
Check 'its version' ((& "$dir\bfazai.exe" --version) -eq "bfazai $version")
Check 'Windows lists it' ((Get-ItemProperty $entry).DisplayVersion -eq $version)
Check 'the Start menu has it' (Test-Path "$([Environment]::GetFolderPath('Programs'))\bfazai.lnk")
Check 'it does not start at login by itself' (!(Get-ItemProperty $run -Name bfazai -ErrorAction Ignore))
$said = (& "$dir\bfazai.exe" browser install edge) -join "`n"; $said
Check 'it names the folder of its extension' ($said.Contains("$dir\extension"))
& "$dir\bfazai.exe" autostart on

Start-Process "$dir\bfazaiw.exe"
$state = ''; foreach ($i in 1..20) { Start-Sleep -Milliseconds 500; $state = (& "$dir\bfazai.exe" ctl status 2>$null) -join ''; if ($state -match '"state"') { break } }
Check 'the daemon answers' ($state -match '"state"')
Check 'it updates while it runs' ((Start-AndWait $setup '/S') -eq 0)
Check 'the old one ended' ((Ours).Count -eq 0)
Check 'it still starts at login' ((Get-ItemProperty $run -Name bfazai -ErrorAction Ignore).bfazai -like "*$dir*")

# Removed while it runs. The uninstaller goes on in a copy of itself, so its exit says nothing.
Start-Process "$dir\bfazaiw.exe"; Start-Sleep 3
Check 'it runs again' ((Ours).Count -gt 0)
$null = Start-AndWait "$dir\uninstall.exe" '/S'
foreach ($i in 1..60) { if (!(Test-Path $entry) -and !(Test-Path $dir)) { break }; Start-Sleep -Milliseconds 500 }
Check 'nothing of it runs' ((Ours).Count -eq 0)
Check 'its folder is gone' (!(Test-Path $dir))
Check 'Windows no longer lists it' (!(Test-Path $entry))
Check 'nor starts it' (!(Get-ItemProperty $run -Name bfazai -ErrorAction Ignore))
Check 'browsers forgot it' (!(Test-Path 'HKCU:\Software\Microsoft\Edge\NativeMessagingHosts\com.bfazai.browser'))
Check 'settings and conversations stay' (Test-Path "$env:LOCALAPPDATA\bfazai")
exit $script:bad
