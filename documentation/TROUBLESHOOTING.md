# Troubleshooting

## 'code' CLI not found
- Reinstall VS Code and enable **Add to PATH**, or
- Open VS Code and run the command **Shell Command: Install 'code' command in PATH**, or
- Run `scripts\scanner.ps1` to see what was detected.

## PowerShell blocks the script
The launchers already use `-ExecutionPolicy Bypass`. If you run `.ps1` directly, use:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\install.ps1
```

## Extension install failed
- Check network / proxy and the Marketplace.
- Re-run: `install.bat -Upgrade`.
- Read `extensions/extensions-failed.txt`.

## Settings show a JSON warning
VS Code `settings.json` is JSONC (allows trailing commas/comments). The validator is
tolerant; a warning does not necessarily mean VS Code will reject it.

## Theme "OpenCode Hacker" missing
It is a local extension. Confirm `config/extensions/local.opencode-hacker-1.0.0` exists
and was copied to `%USERPROFILE%\.vscode\extensions\`, then restart VS Code.

## No typing sound after migrate
- Ensure `%USERPROFILE%\.vscode\sounds\keyboard.wav` exists.
- Check the `vscode-animalese.sounds.override` path in settings points to it.
- The installer rewrites this path automatically.

## Disabled extension not restored (e.g. Copilot Chat enabled again)
The disabled state lives in `%APPDATA%\Code\User\globalStorage\state.vscdb`, which does not
exist until VS Code has launched once. Close VS Code, then run `finish-setup.bat`. If it still
says "pending", open VS Code once, close it, and run it again.

## Roll back
Restore the pre-install files from `backup/pre-restore-<timestamp>/` back into
`%APPDATA%\Code\User\`.
