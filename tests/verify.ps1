# Run isolated regression checks without executing the interactive installer or installing apps.
$ErrorActionPreference = 'Stop'
$installerPath = Join-Path (Split-Path $PSScriptRoot) 'install.ps1'
$tokens = $null
$parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($installerPath, [ref]$tokens, [ref]$parseErrors)
if ($parseErrors.Count) { throw ($parseErrors | Out-String) }

foreach ($statement in $ast.EndBlock.Statements) {
    if ($statement -is [System.Management.Automation.Language.FunctionDefinitionAst]) {
        . ([scriptblock]::Create($statement.Extent.Text))
    } elseif ($statement -is [System.Management.Automation.Language.AssignmentStatementAst] -and
              $statement.Left.Extent.Text -in @('$packages', '$scriptVersion')) {
        . ([scriptblock]::Create($statement.Extent.Text))
    }
}

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

$script:chocoCalls = New-Object System.Collections.ArrayList
$script:mockVersion = '2.6.0'
$script:mockExitCode = 0
$script:mockLegacyOCCT = $false
function choco {
    [void]$script:chocoCalls.Add(@($args))
    $global:LASTEXITCODE = $script:mockExitCode
    if ($args[0] -eq '--version') { return $script:mockVersion }
    if ($args[0] -eq 'list') {
        'hwinfo.install|8.30.0', 'cpu-z.portable|3.1.0'
        if ($script:mockLegacyOCCT) { 'occt|16.1.11.99' }
    }
}
$script:winGetCalls = New-Object System.Collections.ArrayList
$script:mockWinGetExitCode = 0
function winget {
    [void]$script:winGetCalls.Add(@($args))
    $global:LASTEXITCODE = $script:mockWinGetExitCode
}
function Create-DesktopShortcutForPackage { param($PackageName) }
function Remove-DesktopShortcutForPackage { param($PackageName) }
function Read-Host { param($Prompt) return 'YES' }
$script:customInstallCount = 0
function Install-TestMem5 { $script:customInstallCount++ }

# Both supported Chocolatey generations must query LOCAL packages.
foreach ($version in @('1.4.0', '2.6.0')) {
    $script:mockVersion = $version
    $script:chocoCalls.Clear()
    $map = Get-ChocoInstalledPackageMap
    Assert-True ($map.Count -eq 2 -and $map.ContainsKey('hwinfo.install')) "Package detection failed for $version"
    $listCall = $script:chocoCalls[1]
    Assert-True (($listCall -contains '--local-only') -eq ($version -eq '1.4.0')) "Wrong local-list flags for $version"
}

# The previously installed HWiNFO dependency must remain managed after the ID change.
$hwinfo = $packages | Where-Object { $_.Name -eq 'hwinfo.install' }
Refresh-PackageInstallStatus -PackageList @($hwinfo) -Quiet
Assert-True $hwinfo.Installed 'Existing HWiNFO install was lost'
Assert-True ((Get-ShortcutDisplayName 'hwinfo.install') -eq 'HWiNFO') 'HWiNFO shortcut mapping failed'

$script:chocoCalls.Clear()
Invoke-PackageInstall -Package @{ Name='cpu-z.portable'; CustomInstall=$false }
$installCall = $script:chocoCalls[0]
Assert-True ($installCall[0] -eq 'upgrade' -and $installCall[1] -eq 'cpu-z.portable') 'Install must also upgrade an existing package'
Assert-True (-not (($installCall -join ' ') -match '--version')) 'Install unexpectedly pins a version'

# Update only installed managed tools, using the provider for each tool.
$script:chocoCalls.Clear()
$script:winGetCalls.Clear()
$occt = $packages | Where-Object { $_.Name -eq 'occt' }
Refresh-PackageInstallStatus -PackageList @($occt) -Quiet
Assert-True ($occt.Installed -and $occt.WinGetInstalled -and -not $occt.ChocoInstalled) 'WinGet OCCT was not detected'
$script:chocoCalls.Clear()
Invoke-UpdateAllInstalled -PackageList @(
    @{ Name='hwinfo.install'; Installed=$true; CustomInstall=$false },
    @{ Name='cinebench'; Installed=$true; CustomInstall=$false },
    @{ Name='gpu-z'; Installed=$false; CustomInstall=$false },
    @{ Name='testmem5'; Installed=$true; CustomInstall=$true },
    $occt
)
Assert-True ($script:chocoCalls.Count -eq 2) 'Update used Chocolatey for an unexpected tool'
Assert-True (($script:chocoCalls[0] -join ' ') -eq 'upgrade hwinfo.install -y --no-progress') 'Update omitted HWiNFO'
Assert-True (($script:chocoCalls[1] -join ' ') -eq 'upgrade cinebench -y --no-progress') 'Update omitted Cinebench'
Assert-True ($script:customInstallCount -eq 1) 'Custom update route failed'
$winGetInstall = $script:winGetCalls[1]
Assert-True ($winGetInstall[0] -eq 'install' -and $winGetInstall -contains 'OCBase.OCCT.Personal' -and $winGetInstall -contains '--exact') 'OCCT update did not use the precise WinGet package'
Assert-True (-not ($winGetInstall -contains '--ignore-security-hash')) 'OCCT installation bypassed checksum validation'

$script:mockWinGetExitCode = 0x8A15002B
Invoke-PackageInstall -Package $occt # Already current.
$script:mockWinGetExitCode = 0
Invoke-PackageUninstall -Package $occt
Assert-True ($script:winGetCalls[$script:winGetCalls.Count - 1][0] -eq 'uninstall') 'OCCT removal did not use WinGet'

# A failed WinGet install must leave the previous OCCT intact and let the next tool run.
$script:mockWinGetExitCode = 0x8A150014
$script:mockLegacyOCCT = $true
Refresh-PackageInstallStatus -PackageList @($occt) -Quiet
Assert-True ($occt.Installed -and $occt.ChocoInstalled -and -not $occt.WinGetInstalled) 'Legacy OCCT was not detected'
$script:chocoCalls.Clear()
$script:mockWinGetExitCode = 1
$batchOutput = Invoke-InstallSelected -SelectedPackages @($occt, $hwinfo) 6>&1 | Out-String
Assert-True ($script:chocoCalls.Count -eq 1 -and $script:chocoCalls[0][1] -eq 'hwinfo.install') 'OCCT failure removed the previous version or halted the batch'
Assert-True ($batchOutput -match 'Completed with errors: OCCT' -and $batchOutput -notmatch 'Completed successfully') 'OCCT failure was reported as success'

# A successful WinGet install replaces the legacy package.
$script:chocoCalls.Clear()
$script:mockWinGetExitCode = 0
Invoke-PackageInstall -Package $occt
Assert-True (($script:chocoCalls[0] -join ' ') -eq 'uninstall occt -y --no-progress') 'Legacy OCCT was not removed after migration'

$script:mockExitCode = 1
$batchOutput = Invoke-UpdateAllInstalled -PackageList @($hwinfo) 6>&1 | Out-String
Assert-True ($batchOutput -match 'Chocolatey failed' -and $batchOutput -match 'Completed with errors: HWiNFO') 'Failed Chocolatey update was reported as success'
Assert-ChocolateySuccess -ExitCode 3010 -Action 'testing reboot code'
$script:mockExitCode = 0

# Preserve saved state on Windows PowerShell 5.1 as well as PowerShell 7.
$stateFile = Join-Path ([IO.Path]::GetTempPath()) ('oc-tools-test-' + [guid]::NewGuid().ToString('N') + '.json')
try {
    '{"Version":"2.0.0","ComputerName":"TEST","RunCount":4,"LastAction":"update-all","LastKnownInstalled":["cinebench"]}' |
        Set-Content -LiteralPath $stateFile -Encoding UTF8
    $loadedState = Load-InstallerState
    Assert-True ($loadedState.RunCount -eq 4 -and $loadedState.LastAction -eq 'update-all') 'Saved state was reset'
    Assert-True ($loadedState.LastKnownInstalled[0] -eq 'cinebench') 'Saved package list was lost'
} finally {
    if (Test-Path -LiteralPath $stateFile) { Remove-Item -LiteralPath $stateFile -Force }
}

Write-Host "PASS: syntax and isolated regression checks on PowerShell $($PSVersionTable.PSVersion)" -ForegroundColor Green
