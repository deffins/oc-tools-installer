# Verified versions

Checked 2026-12-02. The checks cover versions published by each source. WinGet
downloaded and verified the installer hash for OCCT 17.2.5.0. Chocolatey tools are
unpinned so later approved stable packages
remain available without editing the script. User-configured sources and pins can
affect the version installed.

| Tool | Version listed by the installation source | Source |
| --- | --- | --- |
| HWiNFO | 8.30.0 (`hwinfo.install`) | https://community.chocolatey.org/packages/hwinfo.install |
| CPU-Z | 3.1.0 package / 3.01 vendor | https://community.chocolatey.org/packages/cpu-z.portable ; https://www.cpuid.com/softwares/cpu-z.html |
| GPU-Z | 2.72.0 | https://community.chocolatey.org/packages/gpu-z |
| AIDA64 Extreme | 8.40.5000 | https://community.chocolatey.org/packages/aida64-extreme |
| Prime95 | 30.19.20 (30.19 build 20) | https://community.chocolatey.org/packages/prime95 |
| OCCT Personal | 17.2.5.0 (`OCBase.OCCT.Personal`, portable x64) | [WinGet manifest](https://github.com/microsoft/winget-pkgs/blob/master/manifests/o/OCBase/OCCT/Personal/17.2.5.0/OCBase.OCCT.Personal.installer.yaml) |
| FurMark classic | 1.38.1.0 | https://community.chocolatey.org/packages/furmark |
| Cinebench | 2026.1.3 | https://community.chocolatey.org/packages/cinebench |
| Cinebench R23 | 23.200 | https://community.chocolatey.org/packages/cinebench/23.200 ; https://installer.maxon.net/cinebench/CinebenchR23.zip |
| TestMem5 | 0.13.1 (latest published release) | https://github.com/CoolCmd/TestMem5/releases |
| CrystalDiskMark Portable | 9.0.0 | https://community.chocolatey.org/packages/crystaldiskmark.portable |

HWiNFO uses the `hwinfo.install` package directly. The default approved version
in the repository is 8.30.0.

FurMark 2 uses a separate package. Its availability as an approved default-source
package could not be verified; retain classic FurMark rather than silently changing
package identity. R23 remains separate from the latest Cinebench to preserve older
benchmark comparisons. TestMem5's existing direct download is already current.

Chocolatey 2+ local-list behavior:
https://docs.chocolatey.org/en-us/choco/commands/list/
https://docs.chocolatey.org/en-us/guides/upgrading-to-chocolatey-v2-v6/

Upgrade installs missing packages as well as updating existing ones:
https://docs.chocolatey.org/en-us/choco/commands/upgrade/
