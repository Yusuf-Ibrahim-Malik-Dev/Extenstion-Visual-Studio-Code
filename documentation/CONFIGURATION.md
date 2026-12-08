# Configuration

## Source locations (source machine)

- User settings: `%APPDATA%\Code\User\settings.json`
- Keybindings: `%APPDATA%\Code\User\keybindings.json` (if present)
- Snippets: `%APPDATA%\Code\User\snippets\`
- argv: `%USERPROFILE%\.vscode\argv.json`
- Custom sounds: `%USERPROFILE%\.vscode\sounds\`
- Extensions: `%USERPROFILE%\.vscode\extensions\`

## What is backed up automatically

- `settings.json`, `keybindings.json`, `argv.json`
- All user snippet files
- Custom sound assets referenced by audio extensions
- Full extension inventory (IDs + versions)
- Disabled-extension state (`config/user/disabled-extensions.json`)

## Disabled extensions

VS Code stores the enabled/disabled state in `%APPDATA%\Code\User\globalStorage\state.vscdb`,
not in `settings.json`. Backup reads it and saves just the disabled IDs. The installer writes
them back with the built-in `winsqlite3.dll`; this only works when VS Code is closed and the
state database already exists. Otherwise it reports "pending" - open VS Code once, close it,
then run `finish-setup.bat`.

## Absolute paths

Some settings reference absolute paths (for example the Animalese sound override).
The installer rewrites `vscode-animalese.sounds.override` to the new machine's
`%USERPROFILE%\.vscode\sounds\keyboard.wav` automatically.

If you add other absolute-path settings, edit them after restore.

## Manual restore

Copy the files from `config/user/` into `%APPDATA%\Code\User\` and the
`config/extensions/` folders into `%USERPROFILE%\.vscode\extensions\`.
