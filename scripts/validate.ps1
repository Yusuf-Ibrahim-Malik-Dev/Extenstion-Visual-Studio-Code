#Requires -Version 5.1
<#
.SYNOPSIS
    Compares the current machine against the backup (PRD section 10).
.DESCRIPTION
    Checks extension presence, configuration files and JSON validity, then
    writes reports/validation-report.md with a status:
    SUCCESS / PARTIAL SUCCESS / FAILED / REQUIRES MANUAL ACTION.
#>
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-ProjectRoot
$log = Start-Log 'validate'

$info = Get-VSCodeInfo
if (-not $info.CodeCli) { Write-Log "VS Code CLI not found; cannot validate." -Level ERR; exit 1 }

$extJson = Join-Path $root 'extensions\extensions.json'
$expected = @()
if (Test-Path -LiteralPath $extJson) { $expected = [array](Get-Content -LiteralPath $extJson -Raw | ConvertFrom-Json) }

$installed = @{}
foreach ($e in (Get-CodeCliExtensions -CodeCli $info.CodeCli)) { $installed[$e.Id.ToLower()] = $e.Version }

$missing = New-Object System.Collections.Generic.List[string]
foreach ($e in $expected) {
    if ($e.source -eq 'local') { continue }
    if (-not $installed.ContainsKey($e.id.ToLower())) { $missing.Add($e.id) }
}

# Local extensions presence by folder name
$localExpected = @($expected | Where-Object { $_.source -eq 'local' })
$localMissing = New-Object System.Collections.Generic.List[string]
foreach ($e in $localExpected) {
    $folder = if ($e.path) { Split-Path -Leaf $e.path } else { $e.id }
    if (-not (Test-Path -LiteralPath (Join-Path $info.ExtensionsDir $folder))) { $localMissing.Add($folder) }
}
foreach ($m in $localMissing) { $missing.Add("$m (local)") }

$configSpecs = @(
    @{ Name = 'settings.json';    Target = (Join-Path $info.UserDataDir 'settings.json');    Pkg = (Join-Path $root 'config\user\settings.json');    Json = $true },
    @{ Name = 'keybindings.json'; Target = (Join-Path $info.UserDataDir 'keybindings.json'); Pkg = (Join-Path $root 'config\user\keybindings.json'); Json = $true },
    @{ Name = 'argv.json';        Target = (Join-Path $info.VsCodeHome 'argv.json');          Pkg = (Join-Path $root 'config\user\argv.json');        Json = $false }
)
$configResults = @()
$requiredMissing = 0
foreach ($spec in $configSpecs) {
    if (-not (Test-Path -LiteralPath $spec.Pkg)) {
        $configResults += [pscustomobject]@{ File = $spec.Name; Present = 'n/a'; JsonOk = '-' }
        continue
    }
    if (Test-Path -LiteralPath $spec.Target) {
        $ok = if ($spec.Json) { Test-JsoncFile -Path $spec.Target } else { $true }
        $configResults += [pscustomobject]@{ File = $spec.Name; Present = 'yes'; JsonOk = $(if ($ok) { 'yes' } else { 'NO' }) }
        if (-not $ok) { $requiredMissing++ }
    } else {
        $configResults += [pscustomobject]@{ File = $spec.Name; Present = 'NO'; JsonOk = '-' }
        $requiredMissing++
    }
}

$status = 'SUCCESS'
if ($missing.Count -gt 0) { $status = 'PARTIAL SUCCESS' }
if ($requiredMissing -gt 0) { $status = 'REQUIRES MANUAL ACTION' }

$nl = [Environment]::NewLine
$missingList = if ($missing.Count) { ($missing | ForEach-Object { '- ' + $_ }) -join $nl } else { 'None.' }
$configTable = ($configResults | ForEach-Object { '| ' + $_.File + ' | ' + $_.Present + ' | ' + $_.JsonOk + ' |' }) -join $nl
$md = @"
# Validation Report

- Generated: $(Get-Date -Format 's')
- Status: **$status**
- Expected extensions: $($expected.Count)
- Installed (CLI): $($installed.Count)
- Missing: $($missing.Count)

## Missing extensions

$missingList

## Configuration

| File | Present | JSON OK |
|------|---------|---------|
$configTable
"@
Set-Content -LiteralPath (Join-Path $root 'reports\validation-report.md') -Value $md -Encoding UTF8

Write-Log ("Validation: {0} (missing {1})" -f $status, $missing.Count) -Level $(if ($status -eq 'SUCCESS') {'OK'} else {'WARN'})
