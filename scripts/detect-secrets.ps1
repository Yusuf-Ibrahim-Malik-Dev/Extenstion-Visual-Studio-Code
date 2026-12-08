#Requires -Version 5.1
<#
.SYNOPSIS
    Advisory secret scanner for collected configuration (PRD section 8).
.DESCRIPTION
    Scans text config files for likely secrets (API keys, tokens, passwords,
    private keys). It does NOT modify or delete anything; it only writes
    reports/secret-scan.md so the user can review before sharing a backup.
#>
[CmdletBinding()]
param(
    [string]$ConfigDir
)

. (Join-Path $PSScriptRoot 'common.ps1')

$root = Get-ProjectRoot
if (-not $ConfigDir) { $ConfigDir = Join-Path $root 'config' }

$patterns = @(
    @{ Name = 'Private key block';     Regex = 'BEGIN (RSA|OPENSSH|EC|PGP) PRIVATE KEY' },
    @{ Name = 'GitHub token';          Regex = 'gh[pousr]_[A-Za-z0-9]{20,}' },
    @{ Name = 'Slack token';           Regex = 'xox[baprs]-[A-Za-z0-9-]{10,}' },
    @{ Name = 'OpenAI-style key';      Regex = 'sk-[A-Za-z0-9]{20,}' },
    @{ Name = 'AWS access key';        Regex = 'AKIA[0-9A-Z]{16}' },
    @{ Name = 'Bearer token';          Regex = 'Bearer\s+[A-Za-z0-9._-]{20,}' },
    @{ Name = 'apiKey setting';        Regex = '(?i)["'']?[A-Za-z0-9_.-]*api[_-]?key["'']?\s*[:=]\s*["''][^"'']{12,}["'']' },
    @{ Name = 'token setting';         Regex = '(?i)["'']?[A-Za-z0-9_.-]*token["'']?\s*[:=]\s*["''][^"'']{12,}["'']' },
    @{ Name = 'password setting';      Regex = '(?i)["'']?[A-Za-z0-9_.-]*passw(or)?d["'']?\s*[:=]\s*["''][^"'']+["'']' }
)

$findings = New-Object System.Collections.Generic.List[object]
if (Test-Path -LiteralPath $ConfigDir) {
    foreach ($file in Get-ChildItem -LiteralPath $ConfigDir -Recurse -File -Include *.json,*.jsonc,*.txt,*.env -ErrorAction SilentlyContinue) {
        $lineNo = 0
        foreach ($line in Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue) {
            $lineNo++
            foreach ($p in $patterns) {
                if ($line -match $p.Regex) {
                    $masked = $line.Trim()
                    if ($masked.Length -gt 100) { $masked = $masked.Substring(0, 100) + '...' }
                    $findings.Add([pscustomobject]@{
                        File   = $file.FullName
                        Line   = $lineNo
                        Kind   = $p.Name
                        Snippet = $masked
                    })
                    break
                }
            }
        }
    }
}

$reportDir = Join-Path $root 'reports'
if (-not (Test-Path -LiteralPath $reportDir)) { New-Item -ItemType Directory -Path $reportDir -Force | Out-Null }
$reportPath = Join-Path $reportDir 'secret-scan.md'

$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine('# Secret Scan (advisory)')
[void]$md.AppendLine('')
[void]$md.AppendLine(("- Generated: {0}" -f (Get-Date -Format 's')))
[void]$md.AppendLine(("- Findings: **{0}**" -f $findings.Count))
[void]$md.AppendLine('')
if ($findings.Count -eq 0) {
    [void]$md.AppendLine('No obvious secrets detected. Still review settings.json manually before sharing.')
} else {
    [void]$md.AppendLine('> Review these before sharing the package. Secrets are NOT auto-removed.')
    [void]$md.AppendLine('')
    foreach ($f in $findings) {
        [void]$md.AppendLine(("- **{0}** in `{1}` line {2}" -f $f.Kind, $f.File, $f.Line))
        [void]$md.AppendLine(("  ``{0}``" -f $f.Snippet))
    }
}
Set-Content -LiteralPath $reportPath -Value $md.ToString() -Encoding UTF8

if ($findings.Count -gt 0) {
    Write-Log ("Secret scan found {0} possible secret(s). See reports/secret-scan.md" -f $findings.Count) -Level WARN
} else {
    Write-Log 'Secret scan: no obvious secrets detected.' -Level OK
}
$findings
