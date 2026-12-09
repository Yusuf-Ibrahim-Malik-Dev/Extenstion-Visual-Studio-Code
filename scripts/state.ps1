#Requires -Version 5.1
# Reads/writes VS Code global state (disabled extensions) using the built-in
# Windows winsqlite3.dll. No external tools required.

$script:SqlTypeLoaded = $false

function Initialize-Sqlite {
    if ($script:SqlTypeLoaded) { return }
    if ('Sq' -as [type]) { $script:SqlTypeLoaded = $true; return }
    $cs = @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class Sq {
  public const int OK = 0;
  public const int DONE = 101;
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_open(byte[] f, out IntPtr db);
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_prepare_v2(IntPtr db, byte[] sql, int n, out IntPtr st, IntPtr tail);
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_step(IntPtr st);
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern IntPtr sqlite3_column_text(IntPtr st, int i);
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_column_bytes(IntPtr st, int i);
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_finalize(IntPtr st);
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_close(IntPtr db);
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_bind_text(IntPtr st, int i, byte[] v, int n, IntPtr destr);
  [DllImport("winsqlite3.dll", CallingConvention=CallingConvention.Cdecl)] public static extern IntPtr sqlite3_errmsg(IntPtr db);

  public static string ReadKey(string path, string key) {
    IntPtr db; if (sqlite3_open(U8Z(path), out db) != OK) return null;
    byte[] sql = U8Z("SELECT value FROM ItemTable WHERE key='" + key.Replace("'", "''") + "'");
    IntPtr st;
    if (sqlite3_prepare_v2(db, sql, sql.Length, out st, IntPtr.Zero) != OK) { sqlite3_close(db); return null; }
    string r = null;
    if (sqlite3_step(st) == 100) {
      IntPtr p = sqlite3_column_text(st, 0); int n = sqlite3_column_bytes(st, 0);
      if (p != IntPtr.Zero && n > 0) { byte[] b = new byte[n]; Marshal.Copy(p, b, 0, n); r = Encoding.UTF8.GetString(b); }
    }
    sqlite3_finalize(st); sqlite3_close(db); return r;
  }

  public static int WriteKey(string path, string key, string val) {
    IntPtr db; if (sqlite3_open(U8Z(path), out db) != OK) return -1;
    byte[] sql = U8Z("INSERT OR REPLACE INTO ItemTable(key,value) VALUES('" + key.Replace("'", "''") + "',?)");
    IntPtr st;
    int rc = sqlite3_prepare_v2(db, sql, sql.Length, out st, IntPtr.Zero);
    if (rc != OK) { sqlite3_close(db); return rc; }
    sqlite3_bind_text(st, 1, U8Z(val), -1, new IntPtr(-1));
    rc = sqlite3_step(st); sqlite3_finalize(st); sqlite3_close(db);
    return (rc == DONE) ? OK : rc;
  }

  static byte[] U8Z(string s) { byte[] b = Encoding.UTF8.GetBytes(s); byte[] z = new byte[b.Length + 1]; Array.Copy(b, z, b.Length); return z; }
}
'@
    Add-Type -TypeDefinition $cs
    $script:SqlTypeLoaded = $true
}

function Read-StateItem {
    param([Parameter(Mandatory)][string]$DatabasePath, [Parameter(Mandatory)][string]$Key)
    Initialize-Sqlite
    return [Sq]::ReadKey($DatabasePath, $Key)
}

function Write-StateItem {
    param([Parameter(Mandatory)][string]$DatabasePath, [Parameter(Mandatory)][string]$Key, [Parameter(Mandatory)][string]$Value)
    Initialize-Sqlite
    return [Sq]::WriteKey($DatabasePath, $Key, $Value)
}

function Get-DisabledExtensionIds {
    param([Parameter(Mandatory)][string]$UserDataDir)
    $db = Join-Path $UserDataDir 'globalStorage\state.vscdb'
    if (-not (Test-Path -LiteralPath $db)) { return @() }
    $tmp = Join-Path $env:TEMP ('vscstate_' + [guid]::NewGuid().ToString('N'))
    $copy = Join-Path $tmp 'state.vscdb'
    try {
        New-Item -ItemType Directory -Path $tmp -Force | Out-Null
        Copy-Item -LiteralPath $db -Destination $copy -Force -ErrorAction Stop
        foreach ($ext in @('-wal', '-shm')) {
            $p = $db + $ext
            if (Test-Path -LiteralPath $p) { Copy-Item -LiteralPath $p -Destination ($copy + $ext) -Force -ErrorAction SilentlyContinue }
        }
        $val = Read-StateItem -DatabasePath $copy -Key 'extensionsIdentifiers/disabled'
    } catch {
        return @()
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ([string]::IsNullOrWhiteSpace($val)) { return @() }
    try { $items = [array]($val | ConvertFrom-Json) } catch { return @() }
    return @($items | ForEach-Object { $_.id } | Where-Object { $_ })
}

function Set-DisabledExtensionIds {
    param([Parameter(Mandatory)][string]$UserDataDir, [string[]]$Ids)
    $db = Join-Path $UserDataDir 'globalStorage\state.vscdb'
    if (-not (Test-Path -LiteralPath $db)) { return 'NO_DB' }
    if (Get-Process -Name Code -ErrorAction SilentlyContinue) { return 'RUNNING' }
    $Ids = @($Ids | Where-Object { $_ })
    $json = if ($Ids.Count -gt 0) { '[' + (($Ids | ForEach-Object { '{"id":"' + $_ + '"}' }) -join ',') + ']' } else { '[]' }
    $rc = Write-StateItem -DatabasePath $db -Key 'extensionsIdentifiers/disabled' -Value $json
    if ($rc -eq 0) { return 'OK' } else { return ("ERR:{0}" -f $rc) }
}
