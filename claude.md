# OC Tools Installer

A PowerShell-based automated installer for essential overclocking and benchmarking tools on Windows.

## What It Does

This tool provides a one-command installation solution for 11 essential overclocking, benchmarking, and diagnostic tools. It features an interactive menu system that lets users select which tools to install, then automatically downloads and installs them using Chocolatey package manager (with custom installers for tools not available in Chocolatey).

## Key Features

- **Interactive Selection Menu**: Arrow-key navigation to select/deselect tools before installation
- **Dual Mode Operation**: Install or uninstall tools with the same script
- **Automated Installation**: Uses Chocolatey for most packages, with custom installers for Cinebench R23 and TestMem5
- **Desktop Shortcuts**: Automatically creates shortcuts for installed tools
- **Progress Indicators**: Visual feedback during downloads and installations
- **Clean Uninstall**: Removes all installed tools, shortcuts, and associated files

## Included Tools

### Monitoring & Diagnostics
- **HWiNFO** v8.30 - Comprehensive hardware monitoring and diagnostics
- **CPU-Z** v3.01 (Chocolatey 3.1.0) - Detailed CPU information and monitoring
- **GPU-Z** v2.70.0 - Graphics card specifications and monitoring
- **AIDA64 Extreme** v8.40.5000 - Professional system info & benchmarks (30-day trial)

### Stress Testing & Benchmarks
- **Prime95** v30.19 - Industry standard CPU stress testing
- **OCCT** Chocolatey v16.1.11.99 - CPU/GPU/RAM stability testing
- **FurMark** v1.38.1 - Intensive GPU stress test
- **Cinebench 2026** v2026.1.3 - CPU/GPU rendering benchmark
- **Cinebench R23** v23.200 - CPU rendering benchmark (custom install)
- **TestMem5** v0.13.1 - RAM stability and overclocking testing (custom install)

### Storage Benchmarks
- **CrystalDiskMark** v9.0.0 - SSD/HDD read/write speed benchmarks

Versions verified 2026-10-17; see `docs/version-sources.md` for availability limits.
Chocolatey installs/upgrades are unpinned. HWiNFO uses `hwinfo.install` directly.

## Technical Implementation

### Architecture
- **Main Script**: `install.ps1` - PowerShell script with interactive menu system
- **Package Manager**: Chocolatey (auto-installed if not present)
- **Custom Installers**: Direct downloads for Cinebench R23 and TestMem5
- **Landing Page**: `index.html` - Latvian-language website with screenshots and instructions

### Installation Sources
- **Chocolatey Packages**: 9 tools from official Chocolatey Community Repository
- **Custom Downloads**:
  - Cinebench R23: Direct from Maxon (https://installer.maxon.net/cinebench/CinebenchR23.zip)
  - TestMem5: GitHub release (https://github.com/CoolCmd/TestMem5/releases)

### Script Features
- Admin privilege checking
- Interactive arrow-key menu navigation
- Progress bars for downloads (custom installs)
- Desktop shortcut creation with smart executable detection
- Clean uninstall with complete removal of files and shortcuts
- Error handling and user feedback
- Mode selection: Install / Uninstall / Exit

## Usage

### Quick Install
```powershell
irm fons.lv/oc-tools/install.ps1 | iex
```

### Alternative (inspect first)
```powershell
Invoke-WebRequest -Uri "https://fons.lv/oc-tools/install.ps1" -OutFile "install.ps1"
.\install.ps1
```

**Note**: Must be run as Administrator in PowerShell.

## File Structure

```
install-script/
├── install.ps1           # Main installation script
├── index.html            # Landing page (Latvian)
├── CHANGELOG.md          # Project changelog
├── updates/              # Detailed update articles
│   └── 2026-02-28-menu-and-status-scan.html
├── screenshots/          # Screenshots for website
│   ├── screenshot-mode.png
│   ├── screenshot-menu.png
│   └── screenshot-install.png
└── claude.md            # This file
```

## Security Considerations

### Source Trust
- **Chocolatey**: Community-moderated packages with SHA256 checksums
- **Official Sources**: All Chocolatey packages download directly from official vendor websites
- **Custom Downloads**: Direct links from trusted sources (Maxon, GitHub)
- **Open Source**: Script is fully visible and open source on GitHub

### Risk Mitigation
- All packages from established, reputable vendors
- Checksums verified by Chocolatey
- No random third-party download sites
- Full transparency - all code visible for review
- GitHub repository available for inspection

### Disclaimer
Users assume all responsibility for tool usage. Stress-testing tools can potentially damage hardware if used improperly.

## Web Presence

### Landing Page Features
- Latvian language interface
- Three screenshots showing workflow
- Detailed tool list with versions and sources
- Copy-paste buttons for commands
- Open Graph meta tags for rich social media previews
- Mobile-responsive design
- Blue gradient theme

### Social Media Preview
- Title: "⚡ OC Tools Installer - Overclocking & Benchmarking Tools"
- Description: "Vienas komandas instalācija 11 būtiskiem rīkiem: HWiNFO, CPU-Z, Prime95, OCCT, FurMark, Cinebench un citiem. Interaktīva izvēlne un automātiska uzstādīšana."
- Image: Interactive menu screenshot
- URL: https://fons.lv/oc-tools/

## Development Notes

### Built With
- PowerShell scripting
- Chocolatey package manager
- HTML/CSS for landing page
- GitHub for source hosting

### Design Decisions
- **Chocolatey First**: Use Chocolatey whenever possible for easier maintenance
- **Custom Fallback**: Manual installation only when unavailable in Chocolatey
- **User Choice**: Interactive menu rather than forcing all installations
- **Clean Uninstall**: Symmetrical install/uninstall for all tools
- **Progress Feedback**: Visual indicators for better UX during long operations

### Recent Updates (2026-02-28)
- Revamped installer menu flow and selection state tracking.
- Fixed main menu Exit behavior.
- Changed default selection to unselected tools.
- Added status-scan animation and explanatory messages.
- Optimized status refresh via one Chocolatey cache query per refresh.
- Added public changelog and detailed update article linked from landing page.

### Why Chocolatey?
Think of it as an "app store" for Windows via command line:
- Eliminates manual browsing/downloading/installing
- Single command to install/update/remove packages
- Verified sources and checksums
- Similar to `apt` (Linux), `brew` (macOS)

## Credits

Created with Claude AI (Anthropic)
- AI: Claude Sonnet 4.5 - Full implementation
- Human: [deffo.pro](https://deffo.pro) - Direction and testing

## Links

- **Website**: https://fons.lv/oc-tools/
- **GitHub**: https://github.com/deffins/oc-tools-installer
- **Script URL**: https://fons.lv/oc-tools/install.ps1
- **Changelog**: https://github.com/deffins/oc-tools-installer/blob/main/CHANGELOG.md

---

**Last Updated**: October 17, 2026
**Version**: 2.1.0
**License**: Open source - use responsibly
