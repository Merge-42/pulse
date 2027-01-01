# Copies pulse.exe to the current user's programs folder and adds it to the Start
# menu. Needs no administrator rights. Run it through `mise run install`.
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:LOCALAPPDATA 'Programs\Pulse'
$exe = Join-Path $dir 'pulse.exe'
$link = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Pulse.lnk'
[void](New-Item -ItemType Directory -Force $dir, (Split-Path $link))
Copy-Item (Join-Path $PSScriptRoot '..\pulse.exe') $exe -Force
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
$shortcut.TargetPath = $exe
$shortcut.WorkingDirectory = $dir
$shortcut.Description = 'WSL Container Manager'
$shortcut.Save()
"Installed $exe and added Pulse to the Start menu."
