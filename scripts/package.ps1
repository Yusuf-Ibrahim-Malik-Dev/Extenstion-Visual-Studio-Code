#Requires -Version 5.1
<#
.SYNOPSIS
    Builds the distributable ZIP package (PRD section 15).
.DESCRIPTION
    Stages only the files needed on a new machine (scripts, config,
    extensions inventory, docs, launchers) and produces
    dist/MY-VSCODE-ENVIRONMENT.zip.
#>
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-ProjectRoot
$log = Start-Log 'package'
Write-Log "Packaging $root"

$dist = Join-Path $root 'dist'
if (-not (Test-Path -LiteralPath $dist)) { New-Item -ItemType Directory -Path $dist -Force | Out-Null }
$staging = Join-Path $dist '_staging'
if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
New-Item -ItemType Directory -Path $staging -Force | Out-Null

$include = @(
    'scripts', 'config', 'extensions', 'documentation', 'reports',
    'install.bat', 'backup.bat', 'restore.bat', 'finish-setup.bat',
    'README.md', 'manifest.json', 'VERSION'
)
foreach ($item in $include) {
    $src = Join-Path $root $item
    if (Test-Path -LiteralPath $src) {
        Copy-Item -LiteralPath $src -Destination (Join-Path $staging $item) -Recurse -Force
    } else {
        Write-Log ("skip missing: {0}" -f $item) -Level WARN
    }
}

# empty working folders
foreach ($d in @('logs','backup')) {
    $p = Join-Path $staging $d
    New-Item -ItemType Directory -Path $p -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $p '.gitkeep') -Value '' -Encoding UTF8
}

$zip = Join-Path $dist 'MY-VSCODE-ENVIRONMENT.zip'
if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }
Compress-Archive -Path (Join-Path $staging '*') -DestinationPath $zip -CompressionLevel Optimal -Force
Remove-Item -LiteralPath $staging -Recurse -Force

$size = [math]::Round((Get-Item -LiteralPath $zip).Length / 1KB, 1)
Write-Log ("Package created: {0} ({1} KB)" -f $zip, $size) -Level OK
