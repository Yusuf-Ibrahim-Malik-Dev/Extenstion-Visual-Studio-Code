#Requires -Version 5.1
<#
.SYNOPSIS
    Applies the saved "disabled extensions" state (e.g. github.copilot-chat).
.DESCRIPTION
    VS Code only stores this in globalStorage/state.vscdb, which does not exist
    until VS Code has launched at least once. Run this AFTER opening VS Code one
    time and closing it (so the DB exists and is not locked).
.PARAMETER UserDataDir Override the VS Code user data directory.
#>
[CmdletBinding()]
param(
    [string]$UserDataDir
)

. (Join-Path $PSScriptRoot 'common.ps1')
. (Join-Path $PSScriptRoot 'state.ps1')

$root = Get-ProjectRoot
$log = Start-Log 'apply-disabled'

$file = Join-Path $root 'config\user\disabled-extensions.json'
if (-not (Test-Path -LiteralPath $file)) {
    Write-Log 'No disabled-extensions.json in package - nothing to do.' -Level OK
    exit 0
}

$ids = @()
try { $ids = @((Get-Content -LiteralPath $file -Raw | ConvertFrom-Json) | Where-Object { $_ }) }
catch { Write-Log "Could not parse disabled-extensions.json: $($_.Exception.Message)" -Level ERR; exit 1 }

if ($ids.Count -eq 0) {
    Write-Log 'Disabled list is empty - nothing to do.' -Level OK
    exit 0
}

$info = Get-VSCodeInfo
$userDir = if ($UserDataDir) { $UserDataDir } else { $info.UserDataDir }

$res = Set-DisabledExtensionIds -UserDataDir $userDir -Ids $ids
switch ($res) {
    'OK' {
        Write-Log ("Disabled extension state applied: {0}" -f ($ids -join ', ')) -Level OK
        Write-Log 'Reload VS Code to see the change.'
        exit 0
    }
    'RUNNING' {
        Write-Log 'VS Code is running. Close all VS Code windows and run this again.' -Level WARN
        exit 2
    }
    'NO_DB' {
        Write-Log "State database not found at $userDir\globalStorage\state.vscdb." -Level WARN
        Write-Log 'Open VS Code once, close it, then run this again.' -Level WARN
        exit 3
    }
    default {
        Write-Log ("Failed to write state: {0}" -f $res) -Level ERR
        exit 1
    }
}
