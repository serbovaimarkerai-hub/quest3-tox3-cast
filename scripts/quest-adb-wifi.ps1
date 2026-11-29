# Enable ADB over Wi-Fi on a Quest 3, then connect to it.
# ADB = Android Debug Bridge, a command-line tool that talks to the headset.
#
# First time after a headset reboot: plug the Quest into this PC with USB,
# unlock the headset, accept "Allow USB debugging" if asked, then run this.
# `adb tcpip 5555` does not survive a reboot — you have to do this again.
#
# Example:
#   .\quest-adb-wifi.ps1
#   .\quest-adb-wifi.ps1 -QuestIp 192.168.1.36 -Adb C:\platform-tools\adb.exe

param(
    [string]$Adb = "C:\platform-tools\adb.exe",
    [string]$QuestIp = "192.168.1.36",
    [int]$Port = 5555,
    [int]$WaitSeconds = 3
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $Adb)) {
    Write-Error "adb not found at '$Adb'. Pass -Adb with the real path."
    exit 1
}

$target = "${QuestIp}:${Port}"

Write-Host "adb: $Adb"
Write-Host "target: $target"
Write-Host ""

Write-Host "Devices currently seen by adb:"
& $Adb devices -l
Write-Host ""

Write-Host "Switching the USB-connected headset to TCP mode on port $Port ..."
& $Adb tcpip $Port
if ($LASTEXITCODE -ne 0) {
    Write-Error "adb tcpip failed (exit $LASTEXITCODE). Plug the headset in over USB and accept the debug prompt."
    exit $LASTEXITCODE
}

Write-Host "Waiting $WaitSeconds s for the daemon to listen on Wi-Fi..."
Start-Sleep -Seconds $WaitSeconds

Write-Host "Connecting to $target ..."
& $Adb connect $target
if ($LASTEXITCODE -ne 0) {
    Write-Error "adb connect failed (exit $LASTEXITCODE). Check the IP, that the VPN is off, and that both devices are on the same LAN."
    exit $LASTEXITCODE
}

Write-Host ""
Write-Host "Devices after connect:"
& $Adb devices -l
