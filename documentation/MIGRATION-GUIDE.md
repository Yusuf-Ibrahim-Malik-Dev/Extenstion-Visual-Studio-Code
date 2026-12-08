# Migration Guide (new laptop, start to finish)

1. **On the old PC** – refresh the backup:
   ```bat
   backup.bat
   powershell -NoProfile -ExecutionPolicy Bypass -File scripts\package.ps1
   ```
   Copy `dist/MY-VSCODE-ENVIRONMENT.zip` to a USB drive / cloud.

2. **On the new PC** – install VS Code (Add to PATH). Do not import old settings manually.

3. Extract the ZIP and run:
   ```bat
   install.bat
   ```

4. Restart VS Code. Verify with:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File scripts\validate.ps1
   ```

5. Log in again where required:
   - Marketplace-authenticated / private extensions
   - AI assistant extensions (Copilot, etc.)
   - MCP servers / external CLIs

6. Review:
   - `reports/validation-report.md`
   - `extensions/extensions-failed.txt`
   - `reports/secret-scan.md`

## Notes

- The personal theme `OpenCode Hacker` is a local extension and is bundled automatically.
- The typing-sound override points to a bundled `keyboard.wav`; the installer fixes the path.
- Profiles: none detected on the source machine, so nothing to migrate.
