<#
.SYNOPSIS
  Shows whether a Neo65 keyboard (or its bootloader) is connected, and which
  firmware revision it reports. Read-only: it changes nothing on the PC or the
  keyboard.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\check-neo65.ps1
#>

# USB IDs taken from the VIA definition files on the official firmware page.
$known = @{
    'VID_FFFE&PID_0015' = 'Neo65 tri-mode hotswap (this guide applies)'
    'VID_4E45&PID_3635' = 'Neo65 wired hotswap ANSI (different firmware - guide does NOT apply)'
    'VID_4E45&PID_3653' = 'Neo65 wired solder (different firmware - guide does NOT apply)'
    'VID_4E45&PID_4355' = 'Neo65 Cu wired or Core Plus wired (different firmware - guide does NOT apply)'
    'VID_36B0&PID_3060' = 'Neo65 Cu tri-mode (different firmware - guide does NOT apply)'
    'VID_36B0&PID_30BB' = 'Neo65 Core Plus tri-mode (different firmware - guide does NOT apply)'
    'VID_342D&PID_DFA0' = 'WB32 bootloader (DFU mode) - ready to flash'
}

$found = $false
$devices = Get-PnpDevice -PresentOnly | Where-Object {
    $_.InstanceId -match '^USB\\VID_' -and $_.InstanceId -notmatch '&MI_'
}

foreach ($dev in $devices) {
    foreach ($id in $known.Keys) {
        if ($dev.InstanceId -notmatch [regex]::Escape($id)) { continue }
        $found = $true

        $name = (Get-PnpDeviceProperty -InstanceId $dev.InstanceId `
                -KeyName 'DEVPKEY_Device_BusReportedDeviceDesc' -ErrorAction SilentlyContinue).Data
        $hwid = (Get-PnpDeviceProperty -InstanceId $dev.InstanceId `
                -KeyName 'DEVPKEY_Device_HardwareIds' -ErrorAction SilentlyContinue).Data |
            Select-Object -First 1

        Write-Host ''
        Write-Host "Found:       $($known[$id])"
        Write-Host "Device name: $name"
        Write-Host "Hardware ID: $hwid"
        Write-Host "Status:      $($dev.Status)"

        if ($id -ne 'VID_342D&PID_DFA0' -and $hwid -match 'REV_(\d{2})(\d{2})') {
            Write-Host ("Firmware:    {0}.{1}" -f [int]$Matches[1], $Matches[2])
        }
    }
}

if (-not $found) {
    Write-Host ''
    Write-Host 'No Neo65 or WB32 bootloader found over USB.'
    Write-Host 'Check the cable, try a port on the PC itself, and make sure the board'
    Write-Host 'is in wired mode (hold Fn, tap Tab until the light under Esc flashes).'
}
Write-Host ''
