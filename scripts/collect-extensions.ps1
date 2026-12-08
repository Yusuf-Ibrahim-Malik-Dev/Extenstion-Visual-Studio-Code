#Requires -Version 5.1
<#
.SYNOPSIS
    Builds the complete extension inventory (PRD section 3.3).
.DESCRIPTION
    Reads extensions via the 'code' CLI and the on-disk extensions folder so
    locally installed / unpacked extensions are not lost. Writes:
      extensions/extensions.txt
      extensions/extensions.json
      extensions/extensions-failed.txt
      extensions/extensions-unavailable.txt
      extensions/reports/extensions-full-report.md
    Also copies local (non-marketplace) extension folders into config/extensions
    so they can be deployed on a new machine.
#>
[CmdletBinding()]
param(
    [string]$OutputDir,
    [string]$LocalExtCopyDir
)

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-ProjectRoot
if (-not $OutputDir)     { $OutputDir = Join-Path $root 'extensions' }
if (-not $LocalExtCopyDir) { $LocalExtCopyDir = Join-Path $root 'config\extensions' }
foreach ($d in @($OutputDir, (Join-Path $OutputDir 'reports'), $LocalExtCopyDir)) {
    if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

$info = Get-VSCodeInfo
if (-not $info.CodeCli) { throw "The 'code' CLI was not found. Cannot collect extensions." }

$cli   = Get-CodeCliExtensions -CodeCli $info.CodeCli
$disk  = Get-FolderExtensions -ExtensionsDir $info.ExtensionsDir
$cliIds = @{}; foreach ($e in $cli) { $cliIds[$e.Id.ToLower()] = $e }

$all = New-Object System.Collections.Generic.List[object]
$seen = @{}

foreach ($e in $cli) {
    $parts = $e.Id.Split('.'); $pub = $parts[0]; $name = ($parts[1..($parts.Count-1)] -join '.')
    $all.Add([pscustomobject]@{
        id = $e.Id; version = $e.Version; publisher = $pub; name = $name
        source = 'marketplace'; installedViaCli = $true; path = $null
    })
    $seen[$e.Id.ToLower()] = $true
}

$locals = @()
foreach ($e in $disk) {
    if ($seen.ContainsKey($e.Id.ToLower())) { continue }
    $parts = $e.Id.Split('.'); $pub = $parts[0]; $name = ($parts[1..($parts.Count-1)] -join '.')
    $all.Add([pscustomobject]@{
        id = $e.Id; version = $e.Version; publisher = $pub; name = $name
        source = 'local'; installedViaCli = $false; path = $e.Path
    })
    $locals += $e
    $seen[$e.Id.ToLower()] = $true
}

$sorted = $all | Sort-Object id
$sorted | ForEach-Object { "{0}@{1}" -f $_.id, $_.version } | Set-Content -LiteralPath (Join-Path $OutputDir 'extensions.txt') -Encoding UTF8
$sorted | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $OutputDir 'extensions.json') -Encoding UTF8

# Empty tracking files (populated by installer)
foreach ($f in @('extensions-failed.txt','extensions-unavailable.txt')) {
    $p = Join-Path $OutputDir $f
    if (-not (Test-Path -LiteralPath $p)) { Set-Content -LiteralPath $p -Value '' -Encoding UTF8 }
}

# Copy local extension folders for redeployment
$copiedLocals = @()
foreach ($l in $locals) {
    $dest = Join-Path $LocalExtCopyDir (Split-Path $l.Path -Leaf)
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
    Copy-Item -LiteralPath $l.Path -Destination $dest -Recurse -Force
    $copiedLocals += (Split-Path $l.Path -Leaf)
}

# Report
$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine('# Extension Inventory')
[void]$md.AppendLine('')
[void]$md.AppendLine(("- Generated: {0}" -f (Get-Date -Format 's')))
[void]$md.AppendLine(("- Total extensions: **{0}** ({1} marketplace, {2} local)" -f $sorted.Count, $cli.Count, $locals.Count))
[void]$md.AppendLine('')
[void]$md.AppendLine('| # | Extension ID | Version | Source |')
[void]$md.AppendLine('|---|--------------|---------|--------|')
$i = 0
foreach ($e in $sorted) { $i++; [void]$md.AppendLine(("| {0} | {1} | {2} | {3} |" -f $i, $e.id, $e.version, $e.source)) }
Set-Content -LiteralPath (Join-Path $OutputDir 'reports\extensions-full-report.md') -Value $md.ToString() -Encoding UTF8

Write-Log ("Extension inventory written: {0} total, {1} local copied" -f $sorted.Count, $copiedLocals.Count) -Level OK
if ($copiedLocals.Count) { Write-Log ("Local extensions copied: {0}" -f ($copiedLocals -join ', ')) }

[pscustomobject]@{
    Total = $sorted.Count
    Marketplace = $cli.Count
    Local = $locals.Count
    LocalCopied = $copiedLocals
}
