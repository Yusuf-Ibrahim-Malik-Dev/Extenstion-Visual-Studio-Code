# Extensions

- `extensions/extensions.txt` – one entry per line, `id@version` (CLI format).
- `extensions/extensions.json` – structured inventory with `source`
  (`marketplace` or `local`), version, publisher and name.
- `extensions/reports/extensions-full-report.md` – human-readable table.
- `extensions/extensions-failed.txt` – filled by the installer when something fails.
- `extensions/extensions-unavailable.txt` – reserved for marketplace-unavailable items.

## Marketplace vs local

- **marketplace**: installed with `code --install-extension <id>`.
- **local**: unpacked extensions not present in the CLI list (e.g. a personal theme
  `local.opencode-hacker`). Their folder is bundled under `config/extensions/` and
  copied to `%USERPROFILE%\.vscode\extensions\` during install.

## Re-collecting after changes

Run `backup.bat` again. It overwrites the working inventory and saves a timestamped
snapshot; previous snapshots under `backup/` are preserved.

## If an extension fails to install

- Check network / proxy and marketplace availability.
- Try `install.bat -Upgrade` or install manually from `extensions/extensions.txt`.
- Some extensions need a runtime or auth (AI/MCP); the installer reports them but
  cannot log in for you.
