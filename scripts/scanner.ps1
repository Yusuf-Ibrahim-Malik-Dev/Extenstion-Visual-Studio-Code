#Requires -Version 5.1
<#
.SYNOPSIS
    Detects the local Visual Studio Code installation and environment.
.DESCRIPTION
    Prints a human readable summary, or JSON with -Json. Used by backup.ps1
    and callable standalone for auditing (PRD section 3.1).
#>
[CmdletBinding()]
param([switch]$Json)

. (Join-Path $PSScriptRoot 'common.ps1')

$info = Get-VSCodeInfo
$exts = @()
if ($info.CodeCli) { $exts = Get-CodeCliExtensions -CodeCli $info.CodeCli }

$report = [ordered]@{
    codeCli        = $info.CodeCli
    version        = $info.Version
    commit         = $info.Commit
    arch           = $info.Arch
    userDataDir    = $info.UserDataDir
    vsCodeHome     = $info.VsCodeHome
    extensionsDir  = $info.ExtensionsDir
    extensionCount = $exts.Count
    windowsVersion = $info.WindowsVersion
    architecture   = $info.Architecture
    powershell     = $info.PowerShell
}

if ($Json) {
    $report | ConvertTo-Json -Depth 4
    return
}

Write-Host "MY VS CODE ENVIRONMENT - SCANNER" -ForegroundColor Cyan
Write-Host ("  VS Code CLI      : {0}" -f ($(if ($info.CodeCli) { $info.CodeCli } else { 'NOT FOUND' })))
Write-Host ("  VS Code Version  : {0}" -f ($(if ($info.Version) { $info.Version } else { 'unknown' })))
Write-Host ("  Architecture     : {0}" -f $info.Architecture)
Write-Host ("  User Data Dir    : {0}" -f $info.UserDataDir)
Write-Host ("  Extensions Dir   : {0}" -f $info.ExtensionsDir)
Write-Host ("  Extensions       : {0}" -f $exts.Count)
Write-Host ("  Windows          : {0}" -f $info.WindowsVersion)
Write-Host ("  PowerShell       : {0}" -f $info.PowerShell)
if (-not $info.CodeCli) {
    Write-Host "  WARNING: 'code' CLI not found. Install VS Code and enable 'Add to PATH'." -ForegroundColor Yellow
}
