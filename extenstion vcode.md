# PRD.md

# MY VS CODE ENVIRONMENT

## Complete Configuration Backup, Migration & Automatic Installation Platform

**Project Name:** MY-VSCODE-ENVIRONMENT
**Product Type:** Personal Developer Environment Management
**Target Platform:** Windows 10 / Windows 11
**Primary Application:** Visual Studio Code
**Implementation:** PowerShell, Batch Script, JSON, Markdown
**Package Format:** ZIP / Portable Installation Package
**Version:** 1.0.0

---

# 1. PROJECT OVERVIEW

## 1.1 Background

Saya sudah melakukan konfigurasi Visual Studio Code secara lengkap di komputer utama, termasuk berbagai extension, settings, themes, keyboard shortcuts, snippets, profiles, terminal, debugging, formatter, AI coding tools, dan konfigurasi tambahan lainnya.

Saya ingin seluruh konfigurasi tersebut dikumpulkan menjadi satu project yang dapat digunakan untuk memindahkan lingkungan kerja VS Code ke komputer atau laptop lain.

Tujuannya agar saya tidak perlu:

- Menginstal extension satu per satu.
- Mengatur settings.json kembali.
- Mengatur keyboard shortcuts kembali.
- Mengatur theme dan icon theme.
- Mengatur font editor dan terminal.
- Mengatur formatter setiap bahasa.
- Mengatur debugger.
- Mengatur user snippets.
- Mengatur extension AI.
- Mengatur konfigurasi MCP.
- Mengulang seluruh konfigurasi VS Code dari awal.

## 1.2 Main Objective

Membangun sistem yang dapat:

1. Mendeteksi seluruh konfigurasi VS Code yang sedang digunakan.
2. Mengambil seluruh extension yang terinstal.
3. Mengambil seluruh konfigurasi user dan profile.
4. Mengambil konfigurasi tambahan yang ditemukan.
5. Membuat backup secara otomatis.
6. Mengemas semua konfigurasi menjadi satu paket ZIP.
7. Menginstal ulang seluruh lingkungan VS Code pada perangkat baru.
8. Memulihkan konfigurasi sesuai kondisi komputer sumber.
9. Melakukan validasi hasil backup dan restore.
10. Memungkinkan pembaruan backup setiap kali terdapat perubahan.

**Prinsip utama: SOURCE FIRST.**

Seluruh data harus diambil dari konfigurasi VS Code aktual pada komputer sumber. Jangan mengganti, menyederhanakan, atau membuat konfigurasi berdasarkan asumsi AI Agent.

---

# 2. SCOPE OF PROJECT

## 2.1 Included Features

- Complete VS Code Configuration Backup.
- Complete Extension Inventory.
- Extension Version Tracking.
- VS Code Profiles Backup.
- User Settings Backup.
- Workspace Settings Backup.
- Keyboard Shortcuts Backup.
- User Snippets Backup.
- Themes and Icon Themes Backup.
- Terminal Configuration Backup.
- Formatter Configuration Backup.
- Language Configuration Backup.
- Debugger Configuration Backup.
- Tasks Configuration Backup.
- Git Configuration Reference.
- AI Coding Extension Configuration.
- MCP Configuration Discovery.
- Custom Extension Configuration Discovery.
- Automatic Installation.
- Automatic Restoration.
- Backup Versioning.
- Installation Logging.
- Compatibility Checking.
- Restore Verification.
- ZIP Packaging.

## 2.2 Out of Scope

Hal-hal berikut tidak boleh dilakukan secara otomatis tanpa persetujuan pengguna:

- Menghapus extension.
- Menghapus konfigurasi lama.
- Mengubah konfigurasi asli.
- Mengganti versi extension secara paksa.
- Mengubah konfigurasi sistem Windows.
- Mengambil password atau credential.
- Mengunggah konfigurasi pribadi ke repository publik.
- Menginstal software tambahan yang tidak diperlukan.

---

# 3. COMPLETE CONFIGURATION INVENTORY

AI Agent wajib melakukan audit menyeluruh terhadap seluruh konfigurasi VS Code.

## 3.1 VS Code Application Information

Ambil informasi:

- VS Code Version.
- VS Code Build.
- VS Code Installation Path.
- VS Code Executable Path.
- VS Code User Data Directory.
- VS Code Extensions Directory.
- VS Code Profiles Directory.
- VS Code Insiders Installation jika tersedia.
- VS Code Portable Mode jika tersedia.
- VS Code Command Line Information.
- Windows Version.
- Windows Architecture.
- PowerShell Version.

## 3.2 User Settings

Backup seluruh pengaturan:

- settings.json.
- Editor Settings.
- Workbench Settings.
- Window Settings.
- Files Settings.
- Search Settings.
- Explorer Settings.
- Terminal Settings.
- Accessibility Settings.
- Security Settings.
- Update Settings.
- Telemetry Settings.
- Language-specific Settings.
- Extension-specific Settings.
- Custom Settings.

## 3.3 Extensions

Ambil SEMUA extension yang ditemukan.

Informasi setiap extension:

- Extension ID.
- Extension Name.
- Publisher.
- Installed Version.
- Enabled / Disabled Status jika dapat diketahui.
- Pre-release Status jika tersedia.
- Installation Source jika tersedia.
- VSIX Package jika tersedia.
- Extension Dependencies.
- Extension Compatibility.
- Extension Description jika tersedia.

Jangan membatasi jumlah extension.

Jangan hanya mengambil extension populer.

Jangan mengabaikan extension yang jarang digunakan.

Termasuk extension:

- Microsoft Marketplace.
- Third-party Marketplace.
- Manually Installed VSIX.
- Local Extensions.
- Development Extensions jika dapat diekspor.

Buat file:

- extensions.txt
- extensions.json
- extensions-full-report.md
- extensions-failed.txt
- extensions-unavailable.txt

## 3.4 Keyboard Shortcuts

Backup:

- keybindings.json.
- Custom Keyboard Shortcuts.
- Keybinding Overrides.
- Keyboard Shortcut Customization.

## 3.5 User Snippets

Backup seluruh folder snippets.

Termasuk:

- csharp.json
- vbnet.json
- sql.json
- python.json
- javascript.json
- typescript.json
- php.json
- html.json
- css.json
- json.json
- powershell.json
- Semua snippet lainnya.

Jangan membatasi berdasarkan daftar bahasa tersebut. Ambil semua snippet yang ditemukan.

## 3.6 VS Code Profiles

Backup seluruh profile yang ditemukan:

- Default Profile.
- Custom Profiles.
- Profile Settings.
- Profile Extensions.
- Profile Snippets.
- Profile Keybindings.
- Profile-specific Configuration.
- Profile Icon.
- Profile Name.

Pertahankan identitas dan nama profile.

Pastikan konfigurasi masing-masing profile tidak tercampur.

## 3.7 Themes and Appearance

Backup:

- Color Themes.
- File Icon Themes.
- Product Icon Themes.
- Workbench Appearance.
- Sidebar Layout.
- Activity Bar Settings.
- Panel Layout.
- Editor Layout.
- Font Family.
- Font Size.
- Font Weight.
- Line Height.
- Cursor Style.
- Minimap.
- Bracket Pair Colorization.
- Indentation Guides.
- Editor Rulers.
- Custom CSS Extensions Configuration jika ditemukan.

## 3.8 Terminal Configuration

Backup:

- Integrated Terminal Settings.
- Default Terminal Profile.
- PowerShell Configuration.
- Command Prompt Configuration.
- Git Bash Configuration.
- Terminal Font.
- Terminal Font Size.
- Terminal Colors.
- Terminal Environment Variables.
- Terminal Shell Arguments.
- Terminal Profiles.
- Custom Terminal Configuration.

Jangan mengekspor environment variable yang berisi secret.

## 3.9 Formatter and Code Quality

Audit seluruh formatter:

- Prettier.
- ESLint.
- C# Formatter.
- VB.NET Formatter.
- SQL Formatter.
- Python Formatter.
- PHP Formatter.
- HTML Formatter.
- CSS Formatter.
- XML Formatter.
- JSON Formatter.
- EditorConfig.
- Custom Formatter.

Backup semua konfigurasi formatter yang ditemukan.

## 3.10 Debugger and Tasks

Backup:

- launch.json.
- tasks.json.
- Debug Configurations.
- Debugger Settings.
- Build Tasks.
- Test Tasks.
- Custom Task Definitions.

Termasuk konfigurasi workspace yang ditemukan.

## 3.11 Language-Specific Configuration

Pastikan seluruh konfigurasi untuk bahasa berikut diaudit:

1. C#
2. VB.NET
3. SQL Server / T-SQL
4. Python
5. JavaScript
6. TypeScript
7. PHP
8. HTML
9. CSS
10. SCSS
11. C++
12. Java
13. PowerShell
14. Bash
15. JSON
16. XML
17. YAML
18. Markdown
19. Razor
20. ASP.NET
21. .NET Framework
22. .NET Core / .NET

Jangan hanya mengambil extension bahasa. Ambil seluruh konfigurasi yang berhubungan dengan bahasa tersebut.

## 3.12 Git and Source Control

Audit:

- Git Integration Settings.
- Git Graph Configuration.
- GitLens Configuration.
- Git History Configuration.
- Source Control Settings.
- Git UI Configuration.
- Diff Editor Configuration.
- Merge Editor Configuration.
- Git-related Extensions.

Jangan menyalin private keys, access tokens, atau credential Git.

## 3.13 AI Coding Tools

Audit seluruh extension dan konfigurasi AI yang ditemukan.

Contoh kategori:

- AI Code Completion.
- AI Chat Assistant.
- AI Code Review.
- AI Documentation.
- AI Refactoring.
- AI Agent.
- AI Terminal Integration.
- AI MCP Integration.
- AI Code Generation.

Ambil konfigurasi yang memang berada di dalam VS Code User Data, extension storage, dan workspace.

Jangan mengasumsikan semua konfigurasi AI dapat dipindahkan. Identifikasi konfigurasi yang memerlukan login ulang, API key, atau autentikasi perangkat.

## 3.14 MCP and External Integrations

Audit konfigurasi MCP jika ditemukan di:

- VS Code User Data.
- VS Code Workspace.
- Extension Configuration.
- Project Configuration.
- Custom MCP Configuration Files.

Ambil:

- MCP Server Name.
- Command.
- Arguments.
- Environment Variable Names.
- Configuration Location.
- Associated Extension.
- Server Dependencies.

Jangan mengekspor nilai secret.

Jangan mengasumsikan semua MCP server berjalan otomatis setelah migrasi. Buat daftar dependensi dan instruksi instalasi ulang.

## 3.15 Extension Global Storage

Audit direktori:

- globalStorage.
- workspaceStorage.
- Cached Extension Data.
- Extension State.
- Extension-specific Data.

Bedakan antara konfigurasi yang perlu dipindahkan dan cache yang dapat dibuat ulang.

Jangan menyalin cache secara membabi buta.

## 3.16 Workspace Configuration

Backup konfigurasi workspace yang ditemukan dan diizinkan pengguna.

Termasuk:

- .vscode/settings.json
- .vscode/extensions.json
- .vscode/tasks.json
- .vscode/launch.json
- .editorconfig
- .prettierrc
- .prettierignore
- .eslintrc
- .eslintignore
- Custom Configuration Files

Jangan mengambil seluruh source code project pribadi secara otomatis.

Workspace configuration harus dipisahkan dari User Configuration.

---

# 4. SYSTEM ARCHITECTURE

Gunakan PowerShell sebagai automation engine utama.

Gunakan Batch sebagai launcher.

Gunakan JSON sebagai format metadata.

Gunakan Markdown sebagai dokumentasi.

Gunakan ZIP sebagai distribusi paket.

Komponen:

1. Environment Scanner.
2. Configuration Collector.
3. Extension Inventory Manager.
4. Profile Backup Manager.
5. Configuration Backup Manager.
6. Secret Detection.
7. Compatibility Analyzer.
8. Restore Engine.
9. Extension Installer.
10. Validation Engine.
11. Logging Engine.
12. ZIP Package Generator.

---

# 5. PROJECT STRUCTURE

Buat struktur project berikut:

MY-VSCODE-ENVIRONMENT/

├── README.md
├── PRD.md
├── CHANGELOG.md
├── VERSION
├── manifest.json
├── install.bat
├── backup.bat
├── restore.bat
│
├── config/
│ ├── user/
│ │ ├── settings.json
│ │ ├── keybindings.json
│ │ └── argv.json
│ │
│ ├── profiles/
│ ├── snippets/
│ ├── themes/
│ ├── terminal/
│ ├── formatter/
│ ├── debugger/
│ ├── tasks/
│ ├── language/
│ ├── git/
│ ├── ai/
│ ├── mcp/
│ └── custom/
│
├── extensions/
│ ├── extensions.txt
│ ├── extensions.json
│ ├── vsix/
│ ├── reports/
│ └── unavailable/
│
├── profiles/
│
├── scripts/
│ ├── backup.ps1
│ ├── scanner.ps1
│ ├── collect-extensions.ps1
│ ├── collect-config.ps1
│ ├── collect-profiles.ps1
│ ├── collect-snippets.ps1
│ ├── detect-secrets.ps1
│ ├── compatibility-check.ps1
│ ├── install.ps1
│ ├── install-extensions.ps1
│ ├── restore-config.ps1
│ ├── restore-profiles.ps1
│ ├── validate.ps1
│ ├── generate-report.ps1
│ └── package.ps1
│
├── documentation/
│ ├── README-INSTALLATION.md
│ ├── CONFIGURATION.md
│ ├── EXTENSIONS.md
│ ├── PROFILES.md
│ ├── AI-TOOLS.md
│ ├── MCP.md
│ ├── TROUBLESHOOTING.md
│ └── MIGRATION-GUIDE.md
│
├── reports/
│ ├── environment-report.md
│ ├── extension-report.md
│ ├── configuration-report.md
│ ├── compatibility-report.md
│ └── validation-report.md
│
├── logs/
│
├── backup/
│
└── dist/
└── MY-VSCODE-ENVIRONMENT.zip

Struktur boleh dikembangkan berdasarkan hasil audit aktual.

Jangan menghapus kategori konfigurasi yang ditemukan hanya karena tidak tercantum dalam struktur awal.

---

# 6. AUTOMATIC BACKUP SYSTEM

## 6.1 Backup Command

Pengguna cukup menjalankan:

backup.bat

Sistem otomatis:

1. Mendeteksi instalasi VS Code.
2. Mendeteksi semua VS Code Profiles.
3. Mendeteksi seluruh extension.
4. Mengambil seluruh settings.
5. Mengambil seluruh snippets.
6. Mengambil seluruh keybindings.
7. Mengambil konfigurasi tambahan.
8. Melakukan pemeriksaan secret.
9. Membuat manifest.
10. Membuat laporan.
11. Menghasilkan backup ZIP.

## 6.2 Backup Versioning

Setiap backup mempunyai:

- Backup ID.
- Date.
- Time.
- VS Code Version.
- Windows Version.
- Extension Count.
- Profile Count.
- Configuration Count.
- Backup Status.

Jangan menimpa backup sebelumnya tanpa persetujuan.

Gunakan sistem backup berdasarkan timestamp.

## 6.3 Incremental Backup

Sistem harus mendeteksi:

- Extension baru.
- Extension yang dihapus.
- Extension yang diperbarui.
- Settings yang berubah.
- Snippets yang berubah.
- Profile baru.
- Profile yang berubah.
- Konfigurasi tambahan yang berubah.

Buat laporan perubahan setiap backup.

---

# 7. AUTOMATIC INSTALLATION SYSTEM

## 7.1 Main Installer

File utama:

install.bat

Installer menjalankan install.ps1.

## 7.2 Installation Flow

1. Detect Windows.
2. Detect PowerShell.
3. Detect VS Code.
4. Check VS Code Version.
5. Check `code` CLI.
6. Check available disk space.
7. Read manifest.json.
8. Validate package integrity.
9. Detect existing user configuration.
10. Create pre-install backup.
11. Ask permission before overwriting existing configuration.
12. Install extensions.
13. Install VSIX packages where needed.
14. Restore user settings.
15. Restore keyboard shortcuts.
16. Restore snippets.
17. Restore profiles.
18. Restore supported extension configuration.
19. Validate restored configuration.
20. Generate installation report.

## 7.3 Extension Installation

Install extension menggunakan Extension ID.

Contoh:

code --install-extension ms-dotnettools.csharp

Untuk seluruh extension:

- Baca extensions.txt.
- Periksa apakah extension sudah terinstal.
- Instal extension yang belum tersedia.
- Periksa hasil instalasi.
- Catat extension yang gagal.
- Coba VSIX jika tersedia dan kompatibel.
- Jangan menghapus extension yang sudah terpasang.

Jika Marketplace tidak tersedia, berikan laporan dan jangan menganggap instalasi berhasil.

## 7.4 Profile Restoration

Restore seluruh profile secara terpisah.

Gunakan mekanisme profile VS Code yang didukung.

Jangan menggabungkan seluruh profile ke Default Profile.

Jangan menghapus profile yang sudah ada di komputer target.

## 7.5 Configuration Restoration

Restore file konfigurasi berdasarkan kategori.

Pastikan:

- JSON valid.
- File tidak kosong tanpa alasan.
- Struktur direktori benar.
- Tidak ada file konfigurasi yang tertimpa tanpa backup.
- Tidak ada konfigurasi yang hilang secara diam-diam.

---

# 8. SECURITY REQUIREMENTS

Keamanan menjadi prioritas.

## 8.1 Sensitive Data

Deteksi informasi berikut:

- API Keys.
- Access Tokens.
- Passwords.
- SSH Private Keys.
- Git Credentials.
- Database Passwords.
- Authentication Tokens.
- OAuth Credentials.
- Session Cookies.
- Environment Secrets.

## 8.2 Security Rules

1. Jangan memasukkan secret ke ZIP secara default.
2. Jangan mengunggah secret ke GitHub.
3. Jangan menampilkan token secara lengkap di laporan.
4. Jangan menyalin credential manager Windows.
5. Jangan mengekspor browser session.
6. Jangan mengubah file asli.
7. Gunakan backup sebelum restore.
8. Berikan laporan jika terdapat konfigurasi yang sengaja dikecualikan.
9. Jangan mengirim konfigurasi ke layanan eksternal.
10. Berikan opsi penyimpanan konfigurasi sensitif secara terpisah dan terenkripsi.

---

# 9. COMPATIBILITY MANAGEMENT

Sistem harus menangani perbedaan antara komputer lama dan baru.

Periksa:

- Windows Version.
- Architecture.
- VS Code Version.
- Extension Version.
- Extension Dependencies.
- Runtime Requirements.
- Extension Marketplace Availability.
- Extension Platform Compatibility.
- Required External Applications.
- Required SDK.
- Required CLI Tools.

Jangan mengasumsikan seluruh extension kompatibel.

Buat kategori:

1. Compatible.
2. Requires Update.
3. Requires Manual Installation.
4. Unavailable.
5. Incompatible.
6. Requires Authentication.
7. Requires External Dependency.

---

# 10. VALIDATION SYSTEM

Setelah backup:

- Periksa semua file konfigurasi.
- Periksa jumlah extension.
- Periksa seluruh profile.
- Periksa seluruh snippets.
- Periksa seluruh keybindings.
- Periksa integritas ZIP.
- Periksa manifest.
- Periksa file yang dikecualikan.
- Periksa secret detection.

Setelah restore:

- Bandingkan daftar extension.
- Bandingkan settings.
- Bandingkan snippets.
- Bandingkan keyboard shortcuts.
- Bandingkan profiles.
- Periksa extension yang gagal.
- Periksa konfigurasi yang memerlukan login.
- Buat laporan perbedaan.

Jangan memberikan status SUCCESS jika masih ada item penting yang belum dipulihkan.

Gunakan status:

- SUCCESS.
- PARTIAL SUCCESS.
- FAILED.
- REQUIRES MANUAL ACTION.

---

# 11. USER INTERFACE

Versi pertama menggunakan CLI yang informatif dan mudah digunakan.

Menu utama:

MY VS CODE ENVIRONMENT MANAGER

[1] Complete Backup
[2] Backup Extensions Only
[3] Backup Configuration Only
[4] Restore Complete Environment
[5] Install Extensions
[6] Restore Settings
[7] Restore Profiles
[8] Validate Environment
[9] Generate ZIP Package
[10] View Backup History
[11] View Installation Logs
[12] Exit

Setiap menu harus benar-benar berfungsi.

Tampilkan progress, jumlah file, jumlah extension, status, dan pesan error.

---

# 12. DOCUMENTATION

Buat dokumentasi lengkap:

## README.md

- Project Overview.
- Features.
- Requirements.
- Installation.
- Usage.
- Folder Structure.
- Backup Instructions.
- Restore Instructions.

## EXTENSIONS.md

- Extension Name.
- Extension ID.
- Version.
- Status.
- Installation Method.
- Compatibility.

## CONFIGURATION.md

- Semua konfigurasi yang dicadangkan.
- Lokasi sumber.
- Lokasi backup.
- Cara restore.

## MIGRATION-GUIDE.md

Panduan pindah komputer dari awal sampai selesai.

## TROUBLESHOOTING.md

Penanganan:

- VS Code Not Found.
- CLI Not Found.
- Extension Installation Failed.
- Marketplace Unavailable.
- Invalid JSON.
- Profile Restore Failed.
- Permission Denied.
- Incompatible Extension.
- Missing Dependencies.

---

# 13. ACCEPTANCE CRITERIA

Project dianggap selesai apabila:

1. Seluruh instalasi VS Code aktual berhasil diaudit.
2. Seluruh extension yang ditemukan masuk inventaris.
3. Seluruh profile yang ditemukan masuk inventaris.
4. Seluruh konfigurasi user yang relevan dicadangkan.
5. Seluruh snippets berhasil dicadangkan.
6. Seluruh keyboard shortcuts berhasil dicadangkan.
7. Seluruh theme dan appearance settings berhasil dicadangkan.
8. Seluruh konfigurasi AI yang dapat diekspor berhasil dicadangkan.
9. Seluruh konfigurasi MCP yang ditemukan berhasil diinventarisasi.
10. Secret tidak bocor ke paket.
11. Installer dapat berjalan di Windows baru.
12. Installer dapat melakukan restore.
13. Installer memiliki logging.
14. Backup dapat diperbarui.
15. ZIP dapat diekstrak dan diverifikasi.
16. Tersedia dokumentasi lengkap.
17. Seluruh kegagalan dan konfigurasi yang tidak dapat dipulihkan terdokumentasi.

Target utama adalah replikasi semaksimal mungkin terhadap lingkungan sumber, dengan seluruh pengecualian dilaporkan secara transparan.

---

# 14. IMPLEMENTATION PHASES

## Phase 1 — Environment Discovery

Audit komputer sumber dan identifikasi semua instalasi VS Code.

## Phase 2 — Configuration Inventory

Ambil seluruh extension, settings, profile, snippets, shortcuts, dan konfigurasi lainnya.

## Phase 3 — Backup Engine

Implementasikan backup otomatis dan versioning.

## Phase 4 — Security Engine

Implementasikan secret detection dan exclusion.

## Phase 5 — Installation Engine

Buat installer otomatis untuk komputer baru.

## Phase 6 — Restoration Engine

Pulihkan seluruh konfigurasi sesuai kategori.

## Phase 7 — Validation Engine

Bandingkan hasil backup dan restore.

## Phase 8 — Packaging

Buat ZIP distribusi lengkap.

## Phase 9 — Testing

Lakukan pengujian di profile atau direktori VS Code terpisah sebelum pengujian pada konfigurasi utama.

## Phase 10 — Documentation

Selesaikan seluruh dokumentasi dan panduan migrasi.

---

# 15. FINAL DELIVERABLES

Hasil akhir wajib berupa:

1. MY-VSCODE-ENVIRONMENT/
2. PRD.md
3. README.md
4. manifest.json
5. backup.bat
6. backup.ps1
7. install.bat
8. install.ps1
9. restore.bat
10. restore-config.ps1
11. extensions.txt
12. extensions.json
13. Configuration Backup.
14. Profile Backup.
15. Snippet Backup.
16. Compatibility Report.
17. Validation Report.
18. Installation Log.
19. Documentation.
20. MY-VSCODE-ENVIRONMENT.zip.

---

# 16. FINAL INSTRUCTIONS FOR AI AGENT

JANGAN hanya membuat template atau contoh kode.

Kerjakan project ini langsung pada komputer sumber.

Lakukan audit aktual sebelum membuat backup.

Jangan mengarang daftar extension atau konfigurasi.

Jangan hanya mengambil settings.json.

Jangan hanya mengambil extension list.

Jangan melewatkan profile, snippets, keybindings, global storage, workspace configuration, AI tools, MCP, dan custom settings yang ditemukan.

Jangan mengubah konfigurasi asli.

Jangan menghapus data.

Jangan mengklaim konfigurasi sudah berhasil dipulihkan jika belum diverifikasi.

Jika terdapat konfigurasi yang tidak dapat dipindahkan secara otomatis, dokumentasikan alasan dan langkah manualnya.

Prioritaskan kelengkapan, keamanan, kompatibilitas, dan kemampuan replikasi.

**FINAL GOAL:**

Saya ingin memiliki satu paket MY-VSCODE-ENVIRONMENT.zip yang dapat saya simpan dan gunakan kapan saja.

Ketika membeli laptop baru, saya cukup menginstal VS Code, mengekstrak paket, menjalankan install.bat, dan mendapatkan kembali lingkungan kerja VS Code saya semaksimal mungkin seperti komputer sebelumnya.

Tidak perlu mencari extension satu per satu dan tidak perlu mengatur ulang semuanya dari awal.
