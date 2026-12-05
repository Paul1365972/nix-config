$ErrorActionPreference = 'Stop'
$script = (wsl -d NixOS -- wslpath -u ("$PSScriptRoot\preview-phos.sh" -replace '\', '/'))

wsl -d NixOS -- sh -c "setsid bash '$script' start > /dev/null 2>&1"
if ($LASTEXITCODE) { throw 'The preview machine did not start' }

Write-Host 'F8 opens the viewer menu, where you can leave full screen or quit. The lock screen password is phos.'
& "$env:ProgramFiles\TigerVNC\vncviewer.exe" 127.0.0.1:5901 -FullScreen -RemoteResize=0 | Out-Null
wsl -d NixOS -- bash $script stop
