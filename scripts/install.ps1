#Requires -Version 5.1
<#
.SYNOPSIS
    Restores the backed up VS Code environment on a new machine (PRD section 7).
.DESCRIPTION
    - Verifies the 'code' CLI.
    - Installs every extension listed in extensions/extensions.txt (skips already installed, unless -Upgrade).
    - Deploys local (unpacked) extensions, custom sounds and argv.json.
    - Backs up existing user config before overwriting, then restores settings/keybindings/snippets.
    - Validates JSON and writes an installation report.
.PARAMETER DryRun       Show actions without changing anything.
.PARAMETER Upgrade      Force update of already installed extensions to the stored version.
.PARAMETER Latest       Install the newest available version instead of the exact stored version (default is exact/pinned).
.PARAMETER Pinned       Deprecated alias; exact versions are now the default.
.PARAMETER NoExtensions Skip extension installation.
.PARAMETER NoConfig     Skip configuration restore.
#>
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Upgrade,
    [switch]$Latest,
    [switch]$Pinned,
    [switch]$NoExtensions,
    [switch]$NoConfig
)

. (Join-Path $PSScriptRoot 'common.ps1')
. (Join-Path $PSScriptRoot 'state.ps1')

$root = Get-ProjectRoot
$log = Start-Log 'install'
$status = 'SUCCESS'
$failed = New-Object System.Collections.Generic.List[string]
$usePinned = -not $Latest

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "  MY VS CODE ENVIRONMENT - INSTALLER" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
if ($DryRun) { Write-Log 'DRY RUN - nothing will be changed.' -Level WARN }

$info = Get-VSCodeInfo
if (-not $info.CodeCli) {
    Write-Log "VS Code 'code' CLI not found." -Level ERR
    Write-Log "Install VS Code first and enable 'Add to PATH', then re-run install.bat." -Level ERR
    exit 1
}
Write-Log ("VS Code {0} ({1}) detected at {2}" -f $info.Version, $info.Arch, $info.CodeCli) -Level OK

$extDir   = Join-Path $root 'extensions'
$extJson  = Join-Path $extDir 'extensions.json'
$extTxt   = Join-Path $extDir 'extensions.txt'

$targets = @()
if (Test-Path -LiteralPath $extJson) {
    $targets = [array](Get-Content -LiteralPath $extJson -Raw | ConvertFrom-Json)
} else {
    Write-Log 'extensions/extensions.json not found. Falling back to extensions.txt.' -Level WARN
}

# ---------------- Extensions ----------------
if (-not $NoExtensions) {
    Write-Log '--- Installing extensions ---'
    $installed = @{}
    foreach ($e in (Get-CodeCliExtensions -CodeCli $info.CodeCli)) { $installed[$e.Id.ToLower()] = $e.Version }

    $market = @($targets | Where-Object { $_.source -ne 'local' })
    $i = 0
    foreach ($e in $market) {
        $i++
        $id = $e.id; $ver = $e.version
        $already = $installed.ContainsKey($id.ToLower())
        if ($already -and -not $Upgrade) {
            Write-Host ("  [{0}/{1}] skip {2} (installed)" -f $i, $market.Count, $id) -ForegroundColor DarkGray
            continue
        }
        $spec = if ($usePinned -and $ver) { "$id@$ver" } else { $id }
        Write-Host ("  [{0}/{1}] install {2}" -f $i, $market.Count, $spec) -ForegroundColor Cyan
        if ($DryRun) { continue }
        $codeArgs = @('--install-extension', $spec)
        if ($Upgrade) { $codeArgs += '--force' }
        try {
            $out = & $info.CodeCli @codeArgs 2>&1
            if ($LASTEXITCODE -ne 0) {
                if ($usePinned -and $ver -and $spec -ne $id) {
                    Write-Log ("pinned version failed for {0}, retrying latest" -f $id) -Level WARN
                    $out = & $info.CodeCli '--install-extension' $id 2>&1
                }
            }
            if ($LASTEXITCODE -eq 0) {
                Write-Log ("installed: {0}" -f $spec) -Level OK
            } else {
                Write-Log ("FAILED: {0} -> {1}" -f $spec, ($out -join ' ')) -Level ERR
                $failed.Add($spec); $status = 'PARTIAL SUCCESS'
            }
        } catch {
            Write-Log ("ERROR installing {0}: {1}" -f $spec, $_.Exception.Message) -Level ERR
            $failed.Add($spec); $status = 'PARTIAL SUCCESS'
        }
    }

    # Local unpacked extensions -> copy into user extensions dir
    $localDir = Join-Path $root 'config\extensions'
    if (Test-Path -LiteralPath $localDir) {
        foreach ($src in Get-ChildItem -LiteralPath $localDir -Directory -ErrorAction SilentlyContinue) {
            $dest = Join-Path $info.ExtensionsDir $src.Name
            Write-Host ("  [local] deploy {0}" -f $src.Name) -ForegroundColor Cyan
            if ($DryRun) { continue }
            try {
                if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
                if (-not (Test-Path -LiteralPath $info.ExtensionsDir)) { New-Item -ItemType Directory -Path $info.ExtensionsDir -Force | Out-Null }
                Copy-Item -LiteralPath $src.FullName -Destination $dest -Recurse -Force
                # Drop any stale .obsolete marker so VS Code keeps (and loads) the folder.
                $obsoletePath = Join-Path $info.ExtensionsDir '.obsolete'
                if (Test-Path -LiteralPath $obsoletePath) {
                    try {
                        $obsolete = Get-Content -LiteralPath $obsoletePath -Raw | ConvertFrom-Json
                        if ($obsolete.PSObject.Properties.Name -contains $src.Name) {
                            $obsolete.PSObject.Properties.Remove($src.Name)
                            if ($obsolete.PSObject.Properties.Name.Count -gt 0) {
                                $obsolete | ConvertTo-Json -Compress | Set-Content -LiteralPath $obsoletePath -Encoding UTF8
                            } else {
                                Remove-Item -LiteralPath $obsoletePath -Force
                            }
                        }
                    } catch {
                        Write-Log ("could not update .obsolete marker: {0}" -f $_.Exception.Message) -Level WARN
                    }
                }
                Write-Log ("deployed local extension: {0}" -f $src.Name) -Level OK
            } catch {
                Write-Log ("failed to deploy local extension {0}: {1}" -f $src.Name, $_.Exception.Message) -Level ERR
                $failed.Add($src.Name); $status = 'PARTIAL SUCCESS'
            }
        }
    }
} else {
    Write-Log 'Skipping extensions (-NoExtensions).' -Level WARN
}

# ---------------- Sounds + argv ----------------
$soundsSrc = Join-Path $root 'config\sounds'
if (Test-Path -LiteralPath $soundsSrc) {
    $soundsDest = Join-Path $info.VsCodeHome 'sounds'
    Write-Log '--- Deploying custom sounds ---'
    if (-not $DryRun) {
        if (-not (Test-Path -LiteralPath $soundsDest)) { New-Item -ItemType Directory -Path $soundsDest -Force | Out-Null }
        Copy-Item -Path (Join-Path $soundsSrc '*') -Destination $soundsDest -Force
    }
}

# ---------------- Configuration ----------------
if (-not $NoConfig) {
    Write-Log '--- Restoring configuration ---'
    $userSrc = Join-Path $root 'config\user'
    $userDest = $info.UserDataDir
    if (-not (Test-Path -LiteralPath $userDest)) { New-Item -ItemType Directory -Path $userDest -Force | Out-Null }

    $preRestore = Join-Path $root ("backup\pre-restore-{0}" -f (New-Timestamp))
    if (-not $DryRun) {
        New-Item -ItemType Directory -Path $preRestore -Force | Out-Null
        foreach ($f in @('settings.json','keybindings.json')) {
            $p = Join-Path $userDest $f
            if (Test-Path -LiteralPath $p) { Copy-Item -LiteralPath $p -Destination (Join-Path $preRestore $f) -Force }
        }
        Write-Log ("Existing config backed up to {0}" -f $preRestore) -Level OK
    }

    foreach ($f in @('settings.json','keybindings.json')) {
        $src = Join-Path $userSrc $f
        if (-not (Test-Path -LiteralPath $src)) { continue }
        $dest = Join-Path $userDest $f
        Write-Host ("  restore {0}" -f $f) -ForegroundColor Cyan
        if ($DryRun) { continue }
        Copy-Item -LiteralPath $src -Destination $dest -Force
    }

    # snippets (only if there are snippet files)
    $snipSrc = Join-Path $userSrc 'snippets'
    if (Test-Path -LiteralPath $snipSrc) {
        $snipFiles = @(Get-ChildItem -LiteralPath $snipSrc -File -ErrorAction SilentlyContinue)
        if ($snipFiles.Count -gt 0) {
            $snipDest = Join-Path $userDest 'snippets'
            Write-Host '  restore snippets' -ForegroundColor Cyan
            if (-not $DryRun) {
                if (-not (Test-Path -LiteralPath $snipDest)) { New-Item -ItemType Directory -Path $snipDest -Force | Out-Null }
                foreach ($sf in $snipFiles) { Copy-Item -LiteralPath $sf.FullName -Destination $snipDest -Force }
            }
        }
    }

    # argv.json
    $argvSrc = Join-Path $userSrc 'argv.json'
    if (Test-Path -LiteralPath $argvSrc) {
        Write-Host '  restore argv.json' -ForegroundColor Cyan
        if (-not $DryRun) { Copy-Item -LiteralPath $argvSrc -Destination (Join-Path $info.VsCodeHome 'argv.json') -Force }
    }

    # Fix absolute sound path inside settings.json for the new machine
    $settingsDest = Join-Path $userDest 'settings.json'
    if (-not $DryRun -and (Test-Path -LiteralPath $settingsDest)) {
        $soundPath = (Join-Path $info.VsCodeHome 'sounds\keyboard.wav').Replace('\','\\')
        $text = Get-Content -LiteralPath $settingsDest -Raw
        $text = [regex]::Replace($text, '"vscode-animalese\.sounds\.override"\s*:\s*"[^"]*"', ('"vscode-animalese.sounds.override": "' + $soundPath + '"'))
        Set-Content -LiteralPath $settingsDest -Value $text -Encoding UTF8
        Write-Log 'Patched vscode-animalese.sounds.override to local sound path.' -Level OK
    }

    # Validate JSON/JSONC
    foreach ($f in @('settings.json','keybindings.json')) {
        $p = Join-Path $userDest $f
        if (Test-Path -LiteralPath $p) {
            if (Test-JsoncFile -Path $p) { Write-Log ("JSON OK: {0}" -f $f) -Level OK }
            else { Write-Log ("JSON parse warning (VS Code may still accept JSONC): {0}" -f $f) -Level WARN; $status = 'REQUIRES MANUAL ACTION' }
        }
    }
} else {
    Write-Log 'Skipping configuration (-NoConfig).' -Level WARN
}

# ---------------- Disabled extension state ----------------
$disabledFile = Join-Path $root 'config\user\disabled-extensions.json'
$disabledIds = @()
if (Test-Path -LiteralPath $disabledFile) {
    try { $disabledIds = @((Get-Content -LiteralPath $disabledFile -Raw | ConvertFrom-Json) | Where-Object { $_ }) }
    catch { Write-Log "Could not parse disabled-extensions.json: $($_.Exception.Message)" -Level WARN }
}
$disabledNote = 'none'
if ($disabledIds.Count -gt 0) {
    Write-Log ("--- Restoring disabled extension state ({0}) ---" -f ($disabledIds -join ', '))
    if ($DryRun) {
        $disabledNote = 'would disable: ' + ($disabledIds -join ', ')
        Write-Host ("  would disable: {0}" -f ($disabledIds -join ', ')) -ForegroundColor Cyan
    } else {
        $res = Set-DisabledExtensionIds -UserDataDir $info.UserDataDir -Ids $disabledIds
        switch ($res) {
            'OK' {
                $disabledNote = 'applied: ' + ($disabledIds -join ', ')
                Write-Log ("disabled extension state applied: {0}" -f ($disabledIds -join ', ')) -Level OK
            }
            'RUNNING' {
                $disabledNote = 'pending (VS Code running)'
                Write-Log 'VS Code is running; cannot update extension state. Close VS Code and run finish-setup.bat.' -Level WARN
                $status = 'REQUIRES MANUAL ACTION'
            }
            'NO_DB' {
                $disabledNote = 'pending (state DB not created yet)'
                Write-Log 'VS Code has not created its state database yet. Open VS Code once, close it, then run finish-setup.bat.' -Level WARN
                $status = 'REQUIRES MANUAL ACTION'
            }
            default {
                $disabledNote = "failed ($res)"
                Write-Log ("failed to update disabled extension state: {0}" -f $res) -Level ERR
                $status = 'REQUIRES MANUAL ACTION'
            }
        }
    }
}

# failed list
if ($failed.Count -gt 0) {
    Set-Content -LiteralPath (Join-Path $extDir 'extensions-failed.txt') -Value ($failed -join "`r`n") -Encoding UTF8
}

# Install report
if ($failed.Count) {
    $failList = "## Failed`r`n`r`n" + (($failed | ForEach-Object { '- ' + $_ }) -join [Environment]::NewLine)
} else {
    $failList = 'All requested items were applied.'
}
$report = @"
# Installation Report

- Generated: $(Get-Date -Format 's')
- Status: **$status**
- Dry run: $DryRun
- VS Code: $($info.Version) ($($info.Arch))
- Extensions in package: $($targets.Count)
- Exact versions (pinned): $usePinned
- Disabled extensions: $disabledNote
- Failed items: $($failed.Count)

$failList

## Next steps

1. Restart (or reload) VS Code so extensions and settings are applied.
2. Log-in again for AI / MCP / marketplace-auth extensions if prompted.
3. If disabled extensions show "pending", open VS Code once, close it, then run finish-setup.bat.
4. Review reports/secret-scan.md and extensions/extensions-failed.txt if any.
"@
Set-Content -LiteralPath (Join-Path $root 'reports\validation-report.md') -Value $report -Encoding UTF8

Write-Host "==================================================" -ForegroundColor Cyan
Write-Log ("Install finished: {0}" -f $status) -Level $(if ($status -eq 'SUCCESS') {'OK'} else {'WARN'})
Write-Log "Reload/restart VS Code to apply changes."
exit 0
