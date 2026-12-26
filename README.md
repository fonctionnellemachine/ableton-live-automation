# ableton-live-automation

PowerShell tools to inspect, configure and control **Ableton Live on Windows** —
plus UI-Automation helpers that drive Windows installers unattended.

These scripts started as personal glue for a music-production setup
(Ableton Live 12 Suite, Native Instruments) and are published under the MIT
license so other tinkerers, musicians and IT hobbyists can reuse them instead
of rewriting the same clicks.

## Why

Ableton on Windows is scriptable, but the everyday "keep it healthy" tasks —
is it running? what does its registry state say? swap in a known-good
`Preferences.cfg` without losing the current one? what is inside that dialog
that refuses to be clicked? — are not covered by any official tooling. These
scripts cover exactly that unglamorous ground.

## Tools

| Script | What it does |
| --- | --- |
| `scripts/Get-AbletonStatus.ps1` | One-command health check: Ableton processes, Ableton registry state, optional desktop screenshot to document a broken state. |
| `scripts/Install-LivePreferences.ps1` | Closes Ableton gracefully, backs up `Preferences.cfg`, installs a known-good configuration with rollback, optionally relaunches. |
| `scripts/Dump-WindowTree.ps1` | Dumps the UI-Automation control tree of any window (control type, name, automation id, enabled state) so you can see what a dialog really contains before automating it. |
| `scripts/Invoke-InstallerWizard.ps1` | Drives InstallAware-style installers unattended: clicks Next/Finish, detects stalled pages by hashing the wizard title band, and falls back to the EULA-checkbox position when blocked. |

## Requirements

- Windows 10/11
- Windows PowerShell 5.1+ (no module installation required)
- Ableton Live for the Ableton-specific scripts; any InstallAware-based
  installer for the wizard script

## Quick start

```powershell
# What is Ableton doing right now?
.\scripts\Get-AbletonStatus.ps1

# Same, plus a screenshot of the desktop for the bug report
.\scripts\Get-AbletonStatus.ps1 -ScreenshotPath "$env:TEMP\live_now.png"

# Swap in a known-good preferences file, with backup and relaunch
.\scripts\Install-LivePreferences.ps1 `
  -PreferenceFile .\Preferences_good.cfg `
  -PreferencesDir "$env:APPDATA\Ableton\Live 12 Suite\Preferences" `
  -ExePath "$env:APPDATA\Ableton\Live 12 Suite\Program\Ableton Live 12 Suite.exe"

# See what a dialog contains
.\scripts\Dump-WindowTree.ps1 -WindowTitle 'Some Installer Wizard'

# Install audio software while you make coffee
.\scripts\Invoke-InstallerWizard.ps1 -Exe .\setup.exe
```

Every script supports `-?` / `Get-Help` for its parameters.

## Roadmap

- [ ] Refactor shared helpers (window finding, screenshot, hashing) into a module
- [ ] Parameter validation and stricter error handling
- [ ] Pester tests for the pure-logic parts
- [ ] Changelog and versioned releases
- [ ] Support for more Live versions and for Native Instruments service checks

## Status

Actively maintained by a single non-professional developer who uses these
scripts weekly. Issues and pull requests welcome — especially bug reports
from different Live versions and Windows builds.

## License

[MIT](LICENSE) © 2026 fonctionnellemachine