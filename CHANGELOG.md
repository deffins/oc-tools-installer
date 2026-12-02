# Changelog

All notable changes to this project are documented in this file.

## [2.1.1] - 2026-12-02

- Install and update OCCT Personal through WinGet, which verifies the SHA-256
  for the versioned download from OCBASE. Existing Chocolatey installations
  can be migrated or removed from the menu.
- Continue with the remaining tools after an individual installation, update,
  or removal fails. Show the failed tools before returning to the main menu.
- Refresh the published package versions, including GPU-Z 2.72.0.

## [2.1.0] - 2026-10-17

### Changed
- Refreshed the website's verified versions: CPU-Z 3.01 (Chocolatey 3.1.0),
  GPU-Z 2.70.0, AIDA64 Extreme 8.40.5000, OCCT package 16.1.11.99,
  Cinebench 2026.1.3, and CrystalDiskMark 9.0.0.
- Install now uses unpinned Chocolatey upgrade, which installs missing tools and
  updates existing ones to the latest version available from configured sources.
- Manage HWiNFO through `hwinfo.install` directly, avoiding the older `hwinfo`
  metapackage. Existing installs already have this dependency and remain detectable.
- Documented package-source limitations and retained the verified TestMem5 0.13.1,
  Cinebench R23 23.200, Prime95 30.19 build 20, and classic FurMark 1.38.1.

### Fixed
- Detect installed tools with both Chocolatey 1.x and 2.x (2.x removed `--local-only`).
- Report failed Chocolatey installs/upgrades instead of announcing success.
- Load saved state on Windows PowerShell 5.1 without `ConvertFrom-Json -AsHashtable`.

## [2026-02-28]

### Added
- Added a progress animation and clearer on-screen text while package status scanning is running.

### Changed
- Revamped the installer menu flow and internal selection state tracking.
- Removed the old remove/update-all flow from the interactive menu path.
- Changed default startup selection so tools are not preselected.
- Optimized status refresh by using a single Chocolatey cache query per refresh.

### Fixed
- Fixed main menu exit behavior so choosing Exit properly breaks the outer loop.

### CI / Ops
- Triggered deployment retry after a transient FTP action failure.

### Commits
- `68abc34` Revamp installer menu, state tracking, remove + update-all flows
- `82b9f40` Fix main menu exit option to break outer loop
- `c9a37ca` Set installer defaults to unselected for all tools
- `7e0267e` Add progress animation and explanations for status-scan pauses
- `c26e8f6` Retry deploy after transient FTP action failure
- `f9d8d94` Speed up status scan using one Chocolatey cache query per refresh
