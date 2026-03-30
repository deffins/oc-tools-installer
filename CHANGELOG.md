# Changelog

All notable changes to this project are documented in this file.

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
