$ErrorActionPreference = 'Stop'
$repository = Split-Path $PSScriptRoot
$qemuDirectory = "$env:ProgramFiles\qemu"
$stateDirectory = "$env:LOCALAPPDATA\phos-preview"
$storePort = 5640

$paths = wsl -d NixOS --cd $repository -- nix build `
    .#nixosConfigurations.phos.config.system.build.vm `
    .#nixosConfigurations.phos.pkgs.diod `
    --no-link --print-out-paths
if ($LASTEXITCODE) { throw 'Could not build the preview machine' }

$machinePath = $paths[0].Trim()
$diodPath = $paths[1].Trim()
$systemPath = (wsl -d NixOS -- readlink -f "$machinePath/system").Trim()
$kernelParams = (wsl -d NixOS -- cat "$systemPath/kernel-params").Trim()
$regInfo = (wsl -d NixOS -- grep -oE 'regInfo=[^ ]+' "$machinePath/bin/run-phos-vm").Trim()

New-Item -ItemType Directory -Force $stateDirectory | Out-Null
if ((Get-Content "$stateDirectory\system" -ErrorAction SilentlyContinue) -ne $systemPath) {
    $windowsStateInWsl = (wsl -d NixOS -- wslpath -u ($stateDirectory -replace '\\', '/')).Trim()
    wsl -d NixOS -- sh -c "rm -f '$windowsStateInWsl/kernel' '$windowsStateInWsl/initrd' && cp -L --no-preserve=mode '$systemPath/kernel' '$windowsStateInWsl/kernel' && cp -L --no-preserve=mode '$systemPath/initrd' '$windowsStateInWsl/initrd'"
    if ($LASTEXITCODE) { throw 'Could not copy the preview kernel and initrd' }
    Set-Content "$stateDirectory\system" $systemPath
}

wsl -d NixOS -- pkill -f "diod.*127\.0\.0\.1:$storePort" 2>$null
$diodProcess = Start-Process -FilePath 'wsl.exe' -ArgumentList @(
    '-d', 'NixOS', '--',
    "$diodPath/sbin/diod",
    '-f', '-n', '-H', '-S', '-U', 'paul',
    '-e', '/nix/store', '-o', 'ro',
    '-l', "127.0.0.1:$storePort",
    '-t', '16'
) -NoNewWindow -PassThru

try {
    $ready = $false
    for ($attempt = 0; $attempt -lt 50; $attempt++) {
        try {
            $client = [System.Net.Sockets.TcpClient]::new()
            $client.Connect('127.0.0.1', $storePort)
            $client.Close()
            $ready = $true
            break
        } catch {
            Start-Sleep -Milliseconds 100
        }
    }
    if (-not $ready) { throw 'The Nix store server did not start' }

    Write-Host 'Ctrl+Alt+G grabs or releases keyboard input (needed for Super shortcuts). Ctrl+Alt+F toggles fullscreen. Lock screen password: phos.'
    $previousCompatLayer = $env:__COMPAT_LAYER
    $env:__COMPAT_LAYER = 'HIGHDPIAWARE'
    try {
        & "$qemuDirectory\qemu-system-x86_64.exe" `
            -name phos `
            -machine q35 -accel whpx -smp 8 -m 8G `
            -kernel "$stateDirectory\kernel" `
            -initrd "$stateDirectory\initrd" `
            -append "$kernelParams init=$systemPath/init $regInfo nix_store_9p=10.0.3.2:$storePort console=tty0" `
            -device virtio-vga-gl,xres=1600,yres=1000 `
            -display sdl,gl=core `
            -device virtio-tablet-pci -device virtio-keyboard-pci `
            -device virtio-rng-pci `
            -device intel-hda -device hda-duplex `
            -netdev "user,id=store,net=10.0.3.0/24,host=10.0.3.2" `
            -device "virtio-net-pci,netdev=store,mac=52:54:00:12:34:99" `
            -nic user,model=virtio-net-pci
    } finally {
        $env:__COMPAT_LAYER = $previousCompatLayer
    }
} finally {
    if ($diodProcess -and -not $diodProcess.HasExited) {
        Stop-Process -Id $diodProcess.Id -Force -ErrorAction SilentlyContinue
    }
    wsl -d NixOS -- pkill -f "diod.*127\.0\.0\.1:$storePort" 2>$null
}
