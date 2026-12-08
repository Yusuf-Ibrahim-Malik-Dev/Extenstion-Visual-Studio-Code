#Requires -Version 5.1
# Shared helpers for MY-VSCODE-ENVIRONMENT (PowerShell 5.1 compatible)

$script:ScriptsDir = $PSScriptRoot
if (-not $script:ScriptsDir) { $script:ScriptsDir = Split-Path -Parent $MyInvocation.MyCommand.Path }
$script:Root       = Split-Path -Parent $script:ScriptsDir
$script:LogFile    = $null

function Get-ProjectRoot { $script:Root }

function Start-Log {
    param([Parameter(Mandatory)][string]$Name)
    $logDir = Join-Path $script:Root 'logs'
    if (-not (Test-Path -LiteralPath $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $script:LogFile = Join-Path $logDir ("{0}-{1}.log" -f $Name, $stamp)
    "# {0} {1}" -f $Name, (Get-Date -Format 's') | Out-File -LiteralPath $script:LogFile -Encoding UTF8
    return $script:LogFile
}

function Write-Log {
    param([string]$Message, [ValidateSet('INFO','OK','WARN','ERR')][string]$Level = 'INFO')
    $prefix = switch ($Level) { 'OK' {'[ OK ]'} 'WARN' {'[WARN]'} 'ERR' {'[ERR ]'} default {'[INFO]'} }
    $line = "$prefix $Message"
    switch ($Level) {
        'ERR'  { Write-Host $line -ForegroundColor Red }
        'WARN' { Write-Host $line -ForegroundColor Yellow }
        'OK'   { Write-Host $line -ForegroundColor Green }
        default { Write-Host $line }
    }
    if ($script:LogFile) { $line | Out-File -LiteralPath $script:LogFile -Append -Encoding UTF8 }
}

function Get-CodeCli {
    $cmd = Get-Command code -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\bin\code.cmd'),
        (Join-Path $env:ProgramFiles 'Microsoft VS Code\bin\code.cmd'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft VS Code\bin\code.cmd')
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) { return $c }
    }
    return $null
}

function Get-VSCodeInfo {
    $info = [ordered]@{
        CodeCli        = Get-CodeCli
        Version        = $null
        Commit         = $null
        Arch           = $null
        UserDataDir    = Join-Path $env:APPDATA 'Code\User'
        VsCodeHome     = Join-Path $env:USERPROFILE '.vscode'
        ExtensionsDir  = Join-Path $env:USERPROFILE '.vscode\extensions'
        WindowsVersion = [System.Environment]::OSVersion.VersionString
        Architecture   = $env:PROCESSOR_ARCHITECTURE
        PowerShell     = $PSVersionTable.PSVersion.ToString()
    }
    if ($info.CodeCli) {
        try {
            $out = & $info.CodeCli --version 2>$null
            if ($out -and $out.Count -ge 3) {
                $info.Version = $out[0].Trim()
                $info.Commit  = $out[1].Trim()
                $info.Arch    = $out[2].Trim()
            }
        } catch { }
    }
    return [pscustomobject]$info
}

function Get-CodeCliExtensions {
    param([Parameter(Mandatory)][string]$CodeCli)
    $result = @()
    try {
        $raw = & $CodeCli --list-extensions --show-versions 2>$null
    } catch { return $result }
    foreach ($line in $raw) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $t = $line.Trim()
        $id = $t; $ver = $null
        $at = $t.LastIndexOf('@')
        if ($at -gt 0) { $id = $t.Substring(0, $at); $ver = $t.Substring($at + 1) }
        $result += [pscustomobject]@{ Id = $id; Version = $ver }
    }
    return $result
}

function Get-FolderExtensions {
    param([Parameter(Mandatory)][string]$ExtensionsDir)
    $result = @()
    if (-not (Test-Path -LiteralPath $ExtensionsDir)) { return $result }
    foreach ($d in Get-ChildItem -LiteralPath $ExtensionsDir -Directory -ErrorAction SilentlyContinue) {
        $name = $d.Name
        if ($name.StartsWith('.')) { continue }
        $m = [regex]::Match($name, '^(?<id>.+?)-(?<ver>\d+\.\d+\.\d+.*)$')
        if ($m.Success) {
            $result += [pscustomobject]@{ Id = $m.Groups['id'].Value; Version = $m.Groups['ver'].Value; Path = $d.FullName }
        }
    }
    return $result
}

function ConvertFrom-JsoncText {
    param([string]$Text)
    $t = $Text
    $t = [regex]::Replace($t, '(?s)/\*.*?\*/', '')
    $t = [regex]::Replace($t, '(?m)^\s*//.*$', '')
    $t = [regex]::Replace($t, ',(\s*[}\]])', '$1')
    return ($t | ConvertFrom-Json)
}

function Test-JsoncFile {
    param([Parameter(Mandatory)][string]$Path)
    try {
        $null = ConvertFrom-JsoncText (Get-Content -LiteralPath $Path -Raw)
        return $true
    } catch {
        return $false
    }
}

function ConvertTo-SafeName {
    param([string]$Text)
    return ($Text -replace '[^a-zA-Z0-9._-]', '-')
}

function New-Timestamp { return (Get-Date -Format 'yyyyMMdd-HHmmss') }
