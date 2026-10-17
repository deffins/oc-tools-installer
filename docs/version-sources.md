# Verified versions

Checked 2026-10-17. These are source-availability checks, not end-to-end installation
results. Chocolatey tools are deliberately unpinned so later approved stable packages
remain available without editing the script. User-configured sources and pins can
affect the version installed.

| Tool | Version listed by the installation source | Source |
| --- | --- | --- |
| HWiNFO | 8.30.0 (`hwinfo.install`) | https://community.chocolatey.org/packages/hwinfo.install |
| CPU-Z | 3.1.0 package / 3.01 vendor | https://community.chocolatey.org/packages/cpu-z.portable ; https://www.cpuid.com/softwares/cpu-z.html |
| GPU-Z | 2.70.0 | https://community.chocolatey.org/packages/gpu-z |
| AIDA64 Extreme | 8.40.5000 | https://community.chocolatey.org/packages/aida64-extreme |
| Prime95 | 30.19.20 (30.19 build 20) | https://community.chocolatey.org/packages/prime95 |
| OCCT | 16.1.11.99 package version | https://community.chocolatey.org/packages/occt |
| FurMark classic | 1.38.1.0 | https://community.chocolatey.org/packages/furmark |
| Cinebench | 2026.1.3 | https://community.chocolatey.org/packages/cinebench |
| Cinebench R23 | 23.200 | https://community.chocolatey.org/packages/cinebench/23.200 ; https://installer.maxon.net/cinebench/CinebenchR23.zip |
| TestMem5 | 0.13.1 (latest published release) | https://github.com/CoolCmd/TestMem5/releases |
| CrystalDiskMark Portable | 9.0.0 | https://community.chocolatey.org/packages/crystaldiskmark.portable |

HWiNFO's vendor offers 8.54 (https://www.hwinfo.com/download/), but the `hwinfo`
8.54.0 metapackage is waiting on dependencies and `hwinfo.install` still lists
8.30.0 as approved. Use the install package directly to avoid the older 8.28.0
metapackage. Do not claim 8.54 is installed by this script yet.

FurMark 2 uses a separate package. Its availability as an approved default-source
package could not be verified; retain classic FurMark rather than silently changing
package identity. R23 remains separate from the latest Cinebench to preserve older
benchmark comparisons. TestMem5's existing direct download is already current.

Chocolatey 2+ local-list behavior:
https://docs.chocolatey.org/en-us/choco/commands/list/
https://docs.chocolatey.org/en-us/guides/upgrading-to-chocolatey-v2-v6/

Upgrade installs missing packages as well as updating existing ones:
https://docs.chocolatey.org/en-us/choco/commands/upgrade/
