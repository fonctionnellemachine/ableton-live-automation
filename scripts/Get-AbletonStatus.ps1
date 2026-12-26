<#
.SYNOPSIS
    One-command health check for Ableton Live on Windows.

.DESCRIPTION
    Inspects Ableton-related processes and registry state, and optionally
    captures the desktop to a PNG so a "broken" state can be documented
    after the fact. Turns "why is my DAW broken?" into a single command.

.PARAMETER ProcessPattern
    Regex matched against process names. Default: 'Ableton'.

.PARAMETER RegistryPath
    Registry path to inspect. Default: 'HKCU:\Software\Ableton'.

.PARAMETER ScreenshotPath
    If provided, captures the full virtual desktop to this PNG path.

.EXAMPLE
    .\Get-AbletonStatus.ps1
    .\Get-AbletonStatus.ps1 -ScreenshotPath "$env:TEMP\live_now.png"
#>
[CmdletBinding()]
param(
    [string]$ProcessPattern = 'Ableton',
    [string]$RegistryPath = 'HKCU:\Software\Ableton',
    [string]$ScreenshotPath
)

$ErrorActionPreference = 'Continue'

Write-Host '=== Ableton processes ===' -ForegroundColor Cyan
$procs = Get-Process | Where-Object { $_.ProcessName -match $ProcessPattern }
if ($procs) {
    $procs | Select-Object Id, ProcessName, StartTime | Format-Table -AutoSize
} else {
    Write-Host 'No matching process running.'
}

Write-Host '=== Ableton registry ===' -ForegroundColor Cyan
if (Test-Path $RegistryPath) {
    Get-ChildItem $RegistryPath -ErrorAction SilentlyContinue |
        Select-Object PSChildName | Format-Table -AutoSize
} else {
    Write-Host "Registry path not found: $RegistryPath"
}

if ($ScreenshotPath) {
    Write-Host '=== Desktop screenshot ===' -ForegroundColor Cyan
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    $bounds = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $bmp = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($bounds.Left, $bounds.Top, 0, 0, $bmp.Size)
    $dir = Split-Path $ScreenshotPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    $bmp.Save($ScreenshotPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    Write-Host ("Screenshot saved: {0} ({1:N0} bytes)" -f $ScreenshotPath, (Get-Item $ScreenshotPath).Length)
}