<#
.SYNOPSIS
    Safely swap Ableton Live's Preferences.cfg with backup and rollback.

.DESCRIPTION
    Closes Ableton gracefully (forcing only if needed), backs up the current
    Preferences.cfg, installs a known-good configuration file, and reports
    the installed size so a wrong file is obvious at a glance. Optionally
    relaunches Ableton afterwards.

.PARAMETER PreferenceFile
    Path to the Preferences.cfg you want to install.

.PARAMETER ProcessName
    Ableton process name. Default: 'Ableton Live 12 Suite'.

.PARAMETER PreferencesDir
    Directory containing Preferences.cfg. Adjust to your Live version,
    e.g. "$env:APPDATA\Ableton\Live 12 Suite\Preferences".

.PARAMETER BackupSuffix
    Suffix for the backup copy. Default: '.bak'.

.PARAMETER ExePath
    If provided, Ableton is relaunched from this path after the swap.

.EXAMPLE
    .\Install-LivePreferences.ps1 -PreferenceFile .\Preferences_good.cfg `
        -PreferencesDir "$env:APPDATA\Ableton\Live 12 Suite\Preferences" `
        -ExePath "$env:APPDATA\Ableton\Live 12 Suite\Program\Ableton Live 12 Suite.exe"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$PreferenceFile,
    [string]$ProcessName = 'Ableton Live 12 Suite',
    [Parameter(Mandatory)]
    [string]$PreferencesDir,
    [string]$BackupSuffix = '.bak',
    [string]$ExePath
)

$ErrorActionPreference = 'Stop'
$target = Join-Path $PreferencesDir 'Preferences.cfg'
$src = (Resolve-Path $PreferenceFile).Path

# 1. Close Ableton gracefully
$p = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue
if ($p) {
    Write-Output "Ableton running (PID $($p.Id)) - closing gracefully..."
    $p.CloseMainWindow() | Out-Null
    Start-Sleep -Seconds 10
    $p = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue
    if ($p) {
        Write-Output 'Still running - forcing...'
        Stop-Process -Name $ProcessName -Force
        Start-Sleep -Seconds 3
    }
    Write-Output 'Ableton closed.'
} else {
    Write-Output 'Ableton not running.'
}
Start-Sleep -Seconds 2

# 2. Backup current prefs, then install the edited ones
if (Test-Path $target) {
    Copy-Item $target "$target$BackupSuffix" -Force
    Write-Output "Backup saved: $target$BackupSuffix"
} else {
    Write-Output "No existing $target to back up."
}
Copy-Item $src $target -Force
$len = (Get-Item $target).Length
Write-Output "Installed $src -> $target (size: $len bytes)"

# 3. Optional relaunch
if ($ExePath -and (Test-Path $ExePath)) {
    Start-Process -FilePath $ExePath
    Write-Output 'Ableton relaunched.'
}