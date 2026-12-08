#Requires -Version 5.1
<#
.SYNOPSIS
    Collects VS Code user configuration (PRD sections 3.2, 3.4, 3.5, 3.7).
.DESCRIPTION
    Copies user settings.json, keybindings.json, argv.json, user snippets and
    custom sound assets (used by audio extensions) into config/.
    Never modifies the source files.
#>
[CmdletBinding()]
param(
    [string]$ConfigDir
)

. (Join-Path $PSScriptRoot 'common.ps1')
. (Join-Path $PSScriptRoot 'state.ps1')

$root = Get-ProjectRoot
if (-not $ConfigDir) { $ConfigDir = Join-Path $root 'config' }

$info = Get-VSCodeInfo
$userDir = $info.UserDataDir
$collected = New-Object System.Collections.Generic.List[string]

function Copy-FileSafe {
    param([string]$Source, [string]$Dest)
    if (-not (Test-Path -LiteralPath $Source)) { return $false }
    $destDir = Split-Path $Dest -Parent
    if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
    Copy-Item -LiteralPath $Source -Destination $Dest -Force
    return $true
}

$userOut = Join-Path $ConfigDir 'user'
if (-not (Test-Path -LiteralPath $userOut)) { New-Item -ItemType Directory -Path $userOut -Force | Out-Null }

if (Copy-FileSafe -Source (Join-Path $userDir 'settings.json') -Dest (Join-Path $userOut 'settings.json')) { $collected.Add('config/user/settings.json') }
if (Copy-FileSafe -Source (Join-Path $userDir 'keybindings.json') -Dest (Join-Path $userOut 'keybindings.json')) { $collected.Add('config/user/keybindings.json') }
if (Copy-FileSafe -Source (Join-Path $info.VsCodeHome 'argv.json') -Dest (Join-Path $userOut 'argv.json')) { $collected.Add('config/user/argv.json') }

# User snippets folder
$snipSrc = Join-Path $userDir 'snippets'
if (Test-Path -LiteralPath $snipSrc) {
    $snipDest = Join-Path $userOut 'snippets'
    if (-not (Test-Path -LiteralPath $snipDest)) { New-Item -ItemType Directory -Path $snipDest -Force | Out-Null }
    $snipFiles = Get-ChildItem -LiteralPath $snipSrc -File -ErrorAction SilentlyContinue
    foreach ($f in $snipFiles) {
        Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $snipDest $f.Name) -Force
        $collected.Add("config/user/snippets/$($f.Name)")
    }
}

# Custom sound assets (referenced by vscode-animalese.sounds.override etc.)
$soundSrc = Join-Path $info.VsCodeHome 'sounds'
if (Test-Path -LiteralPath $soundSrc) {
    $soundDest = Join-Path $ConfigDir 'sounds'
    if (-not (Test-Path -LiteralPath $soundDest)) { New-Item -ItemType Directory -Path $soundDest -Force | Out-Null }
    foreach ($f in Get-ChildItem -LiteralPath $soundSrc -File -ErrorAction SilentlyContinue) {
        Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $soundDest $f.Name) -Force
        $collected.Add("config/sounds/$($f.Name)")
    }
}

# Disabled extension state (stored in globalStorage/state.vscdb, not settings.json)
$disabled = @(Get-DisabledExtensionIds -UserDataDir $userDir)
$disabledFile = Join-Path $userOut 'disabled-extensions.json'
if ($disabled.Count -gt 0) {
    ($disabled | ConvertTo-Json -Compress) | Set-Content -LiteralPath $disabledFile -Encoding UTF8
    $collected.Add('config/user/disabled-extensions.json')
    Write-Log ("Captured {0} disabled extension(s): {1}" -f $disabled.Count, ($disabled -join ', ')) -Level OK
} else {
    if (Test-Path -LiteralPath $disabledFile) { Remove-Item -LiteralPath $disabledFile -Force }
}

Write-Log ("Collected {0} configuration file(s) from {1}" -f $collected.Count, $userDir) -Level OK
[pscustomobject]@{ Collected = $collected; Count = $collected.Count; Disabled = $disabled }
