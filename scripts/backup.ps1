#Requires -Version 5.1
<#
.SYNOPSIS
    Creates a complete backup of the current VS Code environment (PRD section 6).
.DESCRIPTION
    1. Detects VS Code. 2. Collects extensions. 3. Collects user config.
    4. Scans for secrets (advisory). 5. Writes manifest.json + reports.
    6. Stores a timestamped snapshot under backup/.
#>
[CmdletBinding()]
param(
    [switch]$SkipSnapshot
)

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-ProjectRoot
$log = Start-Log 'backup'
Write-Log "Project root: $root"
Write-Log "Log file: $log"

$info = Get-VSCodeInfo
if (-not $info.CodeCli) { Write-Log "VS Code 'code' CLI not found. Aborting." -Level ERR; exit 1 }
Write-Log ("VS Code {0} ({1}) at {2}" -f $info.Version, $info.Arch, $info.CodeCli) -Level OK

Write-Log 'Collecting extensions...'
$ext = & (Join-Path $PSScriptRoot 'collect-extensions.ps1')

Write-Log 'Collecting configuration...'
$cfg = & (Join-Path $PSScriptRoot 'collect-config.ps1')

Write-Log 'Scanning for secrets (advisory)...'
$null = & (Join-Path $PSScriptRoot 'detect-secrets.ps1')

$stamp = New-Timestamp
$hasKeybindings = Test-Path -LiteralPath (Join-Path $root 'config\user\keybindings.json')
$hasArgv        = Test-Path -LiteralPath (Join-Path $root 'config\user\argv.json')
$snippetFiles   = @(Get-ChildItem -LiteralPath (Join-Path $root 'config\user\snippets') -File -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
$soundFiles     = @(Get-ChildItem -LiteralPath (Join-Path $root 'config\sounds') -File -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)

$versionText = ''
$versionFile = Join-Path $root 'VERSION'
if (Test-Path -LiteralPath $versionFile) {
    $versionText = ([string](Get-Content -LiteralPath $versionFile -Raw)).Trim()
}
$manifest = [ordered]@{
    name        = 'MY-VSCODE-ENVIRONMENT'
    version     = $versionText
    backupId    = $stamp
    generatedAt = (Get-Date -Format 's')
    source      = [ordered]@{
        vscodeVersion = $info.Version
        commit        = $info.Commit
        arch          = $info.Arch
        windows       = $info.WindowsVersion
        architecture  = $info.Architecture
        powershell    = $info.PowerShell
        userDataDir   = $info.UserDataDir
        extensionsDir = $info.ExtensionsDir
    }
    counts      = [ordered]@{
        extensions  = $ext.Total
        marketplace = $ext.Marketplace
        local       = $ext.Local
        configFiles = $cfg.Count
        disabledExtensions = @($cfg.Disabled).Count
    }
    files       = [ordered]@{
        settings   = (Test-Path -LiteralPath (Join-Path $root 'config\user\settings.json'))
        keybindings = $hasKeybindings
        argv        = $hasArgv
        snippets    = $snippetFiles
        sounds      = $soundFiles
        disabledExtensions = @($cfg.Disabled)
        localExtensions = @($ext.LocalCopied)
    }
    status      = 'SUCCESS'
}
$manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $root 'manifest.json') -Encoding UTF8

# Reports
$envReport = @"
# Environment Report

- Generated: $(Get-Date -Format 's')
- VS Code version: $($info.Version)
- Commit: $($info.Commit)
- Architecture: $($info.Arch)
- CLI: $($info.CodeCli)
- User data: $($info.UserDataDir)
- Extensions dir: $($info.ExtensionsDir)
- Windows: $($info.WindowsVersion)
- PowerShell: $($info.PowerShell)

## Counts

- Extensions: $($ext.Total) ($($ext.Marketplace) marketplace, $($ext.Local) local)
- Config files collected: $($cfg.Count)
- Disabled extensions: $(@($cfg.Disabled).Count)$(if (@($cfg.Disabled).Count) { ' (' + ($cfg.Disabled -join ', ') + ')' } else { '' })
- Local extensions bundled: $(@($ext.LocalCopied).Count)
"@
Set-Content -LiteralPath (Join-Path $root 'reports\environment-report.md') -Value $envReport -Encoding UTF8

$cfgList = ($cfg.Collected | ForEach-Object { '- ' + $_ }) -join [Environment]::NewLine
$cfgReport = @"
# Configuration Report

Backed up user configuration files:

$cfgList

Backup location: config/
Restore target: %APPDATA%\Code\User
"@
Set-Content -LiteralPath (Join-Path $root 'reports\configuration-report.md') -Value $cfgReport -Encoding UTF8

if (-not $SkipSnapshot) {
    $snap = Join-Path $root ("backup\{0}" -f $stamp)
    New-Item -ItemType Directory -Path $snap -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $root 'config') -Destination $snap -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $root 'extensions') -Destination $snap -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $root 'manifest.json') -Destination $snap -Force
    Write-Log ("Snapshot saved: {0}" -f $snap) -Level OK
}

Write-Log ("Backup complete. Extensions: {0}, Config files: {1}" -f $ext.Total, $cfg.Count) -Level OK
