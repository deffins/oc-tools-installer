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
function choco {
    [void]$script:chocoCalls.Add(@($args))
    $global:LASTEXITCODE = $script:mockExitCode
    if ($args[0] -eq '--version') { return $script:mockVersion }
    if ($args[0] -eq 'list') { return @('hwinfo.install|8.30.0', 'cpu-z.portable|3.1.0') }
}
function Create-DesktopShortcutForPackage { param($PackageName) }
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

# Update only installed managed tools, and keep custom installs out of Chocolatey.
$script:chocoCalls.Clear()
Invoke-UpdateAllInstalled -PackageList @(
    @{ Name='hwinfo.install'; Installed=$true; CustomInstall=$false },
    @{ Name='cinebench'; Installed=$true; CustomInstall=$false },
    @{ Name='gpu-z'; Installed=$false; CustomInstall=$false },
    @{ Name='testmem5'; Installed=$true; CustomInstall=$true }
)
$updateCall = $script:chocoCalls[0]
Assert-True ($updateCall[0] -eq 'upgrade' -and $updateCall -contains 'hwinfo.install' -and $updateCall -contains 'cinebench') 'Update omitted installed tools'
Assert-True (-not ($updateCall -contains 'gpu-z') -and -not ($updateCall -contains 'testmem5')) 'Update included unmanaged targets'
Assert-True ($script:customInstallCount -eq 1) 'Custom update route failed'

foreach ($operation in @('install', 'update')) {
    $script:mockExitCode = 1
    $failed = $false
    try {
        if ($operation -eq 'install') {
            Invoke-PackageInstall -Package @{ Name='cpu-z.portable'; CustomInstall=$false }
        } else {
            Invoke-UpdateAllInstalled -PackageList @(@{ Name='cinebench'; Installed=$true; CustomInstall=$false })
        }
    } catch { $failed = $_.Exception.Message -match 'Chocolatey failed' }
    Assert-True $failed "Failed $operation was reported as success"
}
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
