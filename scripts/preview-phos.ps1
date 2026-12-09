$ErrorActionPreference = 'Stop'
$repository = Split-Path $PSScriptRoot
$qemuDirectory = "$env:ProgramFiles\qemu"
$stateDirectory = "$env:LOCALAPPDATA\phos-preview"

$paths = wsl -d NixOS --cd $repository -- nix build `
    '.#nixosConfigurations.phos.config.system.build.vm' `
    '.#nixosConfigurations.phos.pkgs.nfs-utils^out' `
    '.#nixosConfigurations.phos.pkgs.kmod^out' `
    --no-link --print-out-paths
if ($LASTEXITCODE) { throw 'Could not build the preview machine' }

$machinePath = $paths[0].Trim()
$nfsUtilsPath = $paths[1].Trim()
$kmodPath = $paths[2].Trim()
$systemPath = (wsl -d NixOS -- readlink -f "$machinePath/system").Trim()
$kernelParams = (wsl -d NixOS -- cat "$systemPath/kernel-params").Trim()
$regInfo = (wsl -d NixOS -- grep -oE 'regInfo=[^ ]+' "$machinePath/bin/run-phos-vm").Trim()
$wslAddress = (wsl -d NixOS -- ip -4 -o addr show eth0 | ForEach-Object { ($_ -split '\s+')[3] -replace '/.*', '' } | Select-Object -First 1).Trim()

New-Item -ItemType Directory -Force $stateDirectory | Out-Null
if (-not (Test-Path "$stateDirectory\system") -or (Get-Content "$stateDirectory\system") -ne $systemPath) {
    $windowsStateInWsl = (wsl -d NixOS -- wslpath -u ($stateDirectory -replace '\\', '/')).Trim()
    wsl -d NixOS -- sh -c "rm -f '$windowsStateInWsl/kernel' '$windowsStateInWsl/initrd' && cp -L --no-preserve=mode '$systemPath/kernel' '$windowsStateInWsl/kernel' && cp -L --no-preserve=mode '$systemPath/initrd' '$windowsStateInWsl/initrd'"
    if ($LASTEXITCODE) { throw 'Could not copy the preview kernel and initrd' }
    Set-Content "$stateDirectory\system" $systemPath
}

$startNfs = @"
set -eu
$kmodPath/bin/modprobe nfsd
mountpoint -q /proc/fs/nfsd || mount -t nfsd nfsd /proc/fs/nfsd
mkdir -p /var/lib/nfs/v4recovery /etc/exports.d
touch /etc/exports
printf '/nix/store 127.0.0.1(ro,fsid=0,no_subtree_check,insecure,no_root_squash) 10.0.0.0/8(ro,fsid=0,no_subtree_check,insecure,no_root_squash) 172.16.0.0/12(ro,fsid=0,no_subtree_check,insecure,no_root_squash) 192.168.0.0/16(ro,fsid=0,no_subtree_check,insecure,no_root_squash)\n' > /etc/exports.d/phos-preview.exports
$nfsUtilsPath/bin/exportfs -ra
pkill -x rpc.mountd || (( `$? == 1 ))
setsid $nfsUtilsPath/bin/rpc.mountd --no-nfs-version 3 </dev/null >/dev/null 2>&1
$nfsUtilsPath/bin/rpc.nfsd -N 3 -V 4.2 -U 16
"@ -replace "`r", ''
$startNfsFile = "$stateDirectory\start-nfs.sh"
[IO.File]::WriteAllText($startNfsFile, $startNfs, [Text.UTF8Encoding]::new($false))
$startNfsWsl = (wsl -d NixOS -- wslpath -u ($startNfsFile -replace '\\', '/')).Trim()
wsl -d NixOS -u root -- bash $startNfsWsl
if ($LASTEXITCODE) { throw 'Could not start the Nix store NFS server' }

try {
    Write-Host 'Ctrl+Alt+G grabs or releases keyboard input (needed for Super shortcuts). Ctrl+Alt+F toggles fullscreen. Lock screen password: phos.'
    $previousCompatLayer = $env:__COMPAT_LAYER
    $env:__COMPAT_LAYER = 'HIGHDPIAWARE'
    try {
        & "$qemuDirectory\qemu-system-x86_64.exe" `
            -name phos `
            -machine q35 -accel whpx -smp 8 -m 8G `
            -kernel "$stateDirectory\kernel" `
            -initrd "$stateDirectory\initrd" `
            -append "$kernelParams init=$systemPath/init $regInfo nix_store_nfs=$wslAddress console=tty0" `
            -device virtio-vga-gl,xres=1600,yres=1000 `
            -display sdl,gl=core `
            -device virtio-tablet-pci -device virtio-keyboard-pci `
            -device virtio-rng-pci `
            -serial vc -serial null `
            -device intel-hda -device hda-duplex `
            -netdev "user,id=store,net=10.0.3.0/24,host=10.0.3.2" `
            -device "virtio-net-pci,netdev=store,mac=52:54:00:12:34:99" `
            -nic user,model=virtio-net-pci
    } finally {
        $env:__COMPAT_LAYER = $previousCompatLayer
    }
} finally {
    $stopNfs = @"
set -eu
if mountpoint -q /proc/fs/nfsd; then $nfsUtilsPath/bin/rpc.nfsd 0; fi
pkill -x rpc.mountd || (( `$? == 1 ))
rm -f /etc/exports.d/phos-preview.exports
$nfsUtilsPath/bin/exportfs -ra
"@ -replace "`r", ''
    $stopNfsFile = "$stateDirectory\stop-nfs.sh"
    [IO.File]::WriteAllText($stopNfsFile, $stopNfs, [Text.UTF8Encoding]::new($false))
    $stopNfsWsl = (wsl -d NixOS -- wslpath -u ($stopNfsFile -replace '\\', '/')).Trim()
    wsl -d NixOS -u root -- bash $stopNfsWsl
    $stopExitCode = $LASTEXITCODE
    Remove-Item $startNfsFile, $stopNfsFile
    if ($stopExitCode) { throw 'Could not stop the Nix store NFS server' }
}
