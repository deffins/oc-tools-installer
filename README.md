# OC Tools Installer

One-command installation script for essential overclocking and benchmarking tools on Windows.

## Quick Install

Run this command in PowerShell as Administrator:

```powershell
irm fons.lv/oc-tools/install.ps1 | iex
```

## What It Does

This script provides an interactive menu to install, update, or remove 11 tools:

- **HWiNFO, CPU-Z, GPU-Z, AIDA64 Extreme** - Monitoring and diagnostics
- **Prime95, OCCT, FurMark** - Stress testing
- **Cinebench, Cinebench R23** - Rendering benchmarks
- **TestMem5** - RAM stability testing
- **CrystalDiskMark** - Storage benchmarks

Chocolatey-managed tools use the latest stable package available from the configured
Chocolatey sources, without version pins. Selecting Install also upgrades an existing
package. Main menu option **3** updates all detected installed tools. If a tool
fails, the script continues with the remaining tools and lists the failures.
Cinebench R23 and TestMem5 use fixed official downloads that are reapplied on update.
Package availability may lag behind vendor releases.

OCCT Personal uses WinGet (`OCBase.OCCT.Personal`, x64). If the older Chocolatey
package is installed, the script removes it after WinGet successfully installs
OCCT. The remove menu can also remove the older package directly.

See [verified versions and sources](docs/version-sources.md) (2026-12-02).

## Features

- Interactive menu with arrow key navigation
- Select which tools to install
- Automatic Chocolatey installation when a selected tool requires it
- Clean, user-friendly interface

## Manual Installation

If you prefer to review the script first:

```powershell
# Download the script
Invoke-WebRequest -Uri "https://fons.lv/oc-tools/install.ps1" -OutFile "install.ps1"

# Review it
notepad install.ps1

# Run it (as Administrator)
.\install.ps1
```

## Requirements

- Windows 10/11
- PowerShell 5.1 or later
- Administrator privileges
- Internet connection
- Windows App Installer (WinGet) for OCCT Personal

## How to Use

1. Right-click PowerShell and select "Run as Administrator"
2. Paste the install command
3. Choose Install tools, then use arrow keys to navigate the tool list
4. Press SPACE to toggle tool selection
5. Press ENTER to start installation
6. Wait for installation to complete

## Development

View the source on GitHub: https://github.com/deffins/oc-tools-installer

## Changelog

- Full changelog: `CHANGELOG.md`
- 2026-02-28 update article: `updates/2026-02-28-menu-and-status-scan.html`

### Local Testing

```powershell
.\install.ps1
```

### Deployment

This repository uses GitHub Actions to automatically deploy to the web server via FTP on every push to the main branch.

## License

MIT License - Feel free to use and modify as needed.
