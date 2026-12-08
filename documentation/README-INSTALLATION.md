# Installation Guide

## Prerequisites

- Windows 10 / 11 (x64).
- Visual Studio Code installed with the `code` command available in PATH.
  - If `code` is not on PATH, the installer also looks in the default install folders
    (`%LOCALAPPDATA%\Programs\Microsoft VS Code\bin\code.cmd`, `%ProgramFiles%\Microsoft VS Code\bin\code.cmd`).

## Steps on the new machine

1. Extract the ZIP anywhere (e.g. `C:\Tools\MY-VSCODE-ENVIRONMENT`).
2. Double-click `install.bat` (or right-click > Run). No admin rights required.
3. Wait for extension installation to finish. Already-installed extensions are skipped,
   and each extension is installed at the **exact stored version** (fallback to latest only
   if that version is no longer on the Marketplace).
4. If the report says the disabled-extension state is "pending": open VS Code once, close it,
   then double-click `finish-setup.bat`.
5. Open / reload VS Code.

## What gets placed where

| Package path | Target |
|--------------|--------|
| `config/user/settings.json` | `%APPDATA%\Code\User\settings.json` |
| `config/user/keybindings.json` | `%APPDATA%\Code\User\keybindings.json` |
| `config/user/snippets/*` | `%APPDATA%\Code\User\snippets\` |
| `config/user/argv.json` | `%USERPROFILE%\.vscode\argv.json` |
| `config/sounds/*` | `%USERPROFILE%\.vscode\sounds\` |
| `config/extensions/*` | `%USERPROFILE%\.vscode\extensions\` |
| `config/user/disabled-extensions.json` | `globalStorage/state.vscdb` (extensions enabled/disabled) |
| extension IDs + versions | installed through `code --install-extension id@version` |

## Safety

- Existing user settings are copied to `backup/pre-restore-<timestamp>/` before being overwritten.
- Nothing is deleted from your installed extensions.
- Local extension folders are refreshed only for the ones shipped in `config/extensions/`.

## Flags

- `-DryRun` – preview only.
- `-Upgrade` – force update to stored versions.
- `-Latest` – install the newest versions instead of exact stored versions (exact is the default).
- `-NoExtensions` – config only.
- `-NoConfig` – extensions only.
