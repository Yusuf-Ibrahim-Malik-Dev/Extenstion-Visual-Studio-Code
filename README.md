# MY-VSCODE-ENVIRONMENT

Backup, migration, and automatic installation of my personal Visual Studio Code
environment. Built from the actual configuration on the source machine (no
invented extensions or settings).

## What it does

- Inventories **every** installed extension (marketplace + local/unpacked) with versions.
- Backs up user `settings.json`, `keybindings.json`, `argv.json`, snippets, custom sound assets, and the disabled-extension state.
- Restores all of it on a new Windows machine with one command, installing the **exact stored version** of each extension.

## Quick start

### On the source machine (already configured)

```bat
backup.bat
```

This audits VS Code, writes `extensions/extensions.txt` + `extensions.json`,
copies config into `config/`, and saves a timestamped snapshot under `backup/`.

Then build the portable package:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\package.ps1
```

Result: `dist/MY-VSCODE-ENVIRONMENT.zip`.

### On a new laptop

1. Install Visual Studio Code (enable **Add to PATH** during setup).
2. Extract `MY-VSCODE-ENVIRONMENT.zip`.
3. Run:

```bat
install.bat
```

It will:
1. Detect the `code` CLI.
2. Install every missing extension at its **exact stored version** (skips already-installed ones; falls back to latest only if that version is gone).
3. Deploy local/unpacked extensions (e.g. the `OpenCode Hacker` theme) and custom sounds.
4. Back up any existing config to `backup/pre-restore-<timestamp>/` before restoring mine.
5. Restore settings/keybindings/snippets/argv.
6. Restore disabled-extension state (e.g. `github.copilot-chat` disabled).
7. Validate JSON and write `reports/validation-report.md`.

If step 6 reports "pending" (VS Code has not created its state database yet),
open VS Code once, close it, then run `finish-setup.bat`.

Finally **reload/restart VS Code** so everything applies.

## Useful options

| Command | Purpose |
|---------|---------|
| `install.bat -DryRun` | Show what would happen, change nothing |
| `install.bat -Upgrade` | Force update installed extensions |
| `install.bat -Latest` | Install newest versions instead of exact stored versions |
| `finish-setup.bat` | Apply disabled-extension state after VS Code has run once |
| `restore.bat` | Restore config only (no extensions) |
| `powershell -File scripts\validate.ps1` | Compare machine vs backup |
| `powershell -File scripts\scanner.ps1` | Show detected VS Code environment |

## Structure

```
config/user/        settings.json, keybindings.json, argv.json, disabled-extensions.json, snippets/, sounds/
config/extensions/  local/unpacked extensions bundled for redeploy
extensions/         extensions.txt, extensions.json, reports, failed/unavailable lists
scripts/            scanner, collectors, backup, install, validate, package
documentation/      installation, configuration, migration, troubleshooting
reports/            environment / configuration / validation / secret-scan
backup/             timestamped snapshots + pre-restore backups
dist/               MY-VSCODE-ENVIRONMENT.zip
```

## Security

- `scripts/detect-secrets.ps1` scans collected config for API keys/tokens/passwords and writes
  `reports/secret-scan.md` (advisory only; nothing is auto-removed).
- Review before sharing the ZIP publicly. Never commit secrets.

See `documentation/` for details.
