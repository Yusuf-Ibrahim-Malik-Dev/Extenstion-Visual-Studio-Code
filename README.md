# Extenstion Vcode

Cadangan (backup), migrasi, dan instalasi otomatis lingkungan Visual Studio Code pribadi saya.

Project ini dibuat berdasarkan konfigurasi Visual Studio Code yang benar-benar digunakan pada komputer sumber, tanpa menambahkan ekstensi atau pengaturan yang tidak pernah digunakan.

## Fitur Utama

- Mendata **seluruh ekstensi** yang terpasang, baik dari Marketplace maupun ekstensi lokal/unpacked, termasuk nomor versinya.
- Mencadangkan file konfigurasi pengguna seperti `settings.json`, `keybindings.json`, `argv.json`, snippets, aset suara kustom, serta status ekstensi yang dinonaktifkan.
- Memulihkan seluruh konfigurasi tersebut ke komputer Windows baru hanya dengan satu perintah.
- Menginstal ekstensi menggunakan **versi yang sama persis** dengan versi yang tersimpan dalam backup.

## Panduan Penggunaan Cepat

### 1. Pada Komputer Sumber (Komputer yang Sudah Dikonfigurasi)

Jalankan perintah berikut:

```bat
backup.bat
```

Script ini akan melakukan pemindaian terhadap lingkungan Visual Studio Code dan:

- Mengidentifikasi seluruh ekstensi yang terpasang.
- Membuat daftar ekstensi di `extensions/extensions.txt` dan `extensions.json`.
- Menyalin seluruh konfigurasi ke folder `config/`.
- Menyimpan salinan cadangan dengan tanggal dan waktu pembuatan di folder `backup/`.

Setelah proses backup selesai, buat paket portabel menggunakan perintah PowerShell berikut:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\package.ps1
```

Hasilnya adalah file:

```text
dist/Extenstion Vcode.zip
```

File ZIP tersebut berisi seluruh konfigurasi dan kebutuhan migrasi Visual Studio Code yang siap dipindahkan ke komputer lain.

### 2. Pada Laptop atau Komputer Baru

Ikuti langkah-langkah berikut:

1. Instal Visual Studio Code terlebih dahulu. Pastikan opsi **Add to PATH** diaktifkan saat proses instalasi.
2. Ekstrak file `Extenstion Vcode.zip`.
3. Jalankan file berikut:

```bat
install.bat
```

Script instalasi akan menjalankan beberapa proses secara otomatis:

1. Mendeteksi apakah perintah CLI `code` sudah tersedia di sistem.
2. Menginstal seluruh ekstensi yang belum tersedia menggunakan **versi yang sama persis** dengan versi yang tersimpan dalam backup. Ekstensi yang sudah terpasang akan dilewati. Jika versi tertentu sudah tidak tersedia, script akan menggunakan versi terbaru sebagai alternatif.
3. Memasang kembali ekstensi lokal/unpacked, seperti tema `OpenCode Hacker`, serta mengembalikan aset suara kustom.
4. Mencadangkan konfigurasi Visual Studio Code yang sudah ada sebelum menggantinya dengan konfigurasi dari backup. Cadangan disimpan di `backup/pre-restore-<timestamp>/`.
5. Memulihkan seluruh pengaturan, termasuk `settings.json`, `keybindings.json`, snippets, dan `argv.json`.
6. Mengembalikan status ekstensi yang dinonaktifkan, misalnya `github.copilot-chat` yang sebelumnya dinonaktifkan.
7. Memvalidasi file JSON dan membuat laporan hasil validasi di `reports/validation-report.md`.

**Catatan:** Jika pada langkah ke-6 muncul status `pending`, artinya Visual Studio Code belum membuat database status ekstensinya.

Untuk mengatasinya:

1. Buka Visual Studio Code satu kali.
2. Tutup kembali Visual Studio Code.
3. Jalankan:

```bat
finish-setup.bat
```

Terakhir, lakukan **Reload Window** atau restart Visual Studio Code agar seluruh konfigurasi diterapkan.

## Opsi dan Perintah Tambahan

| Perintah | Fungsi |
|---|---|
| `install.bat -DryRun` | Melihat seluruh proses yang akan dijalankan tanpa mengubah konfigurasi atau memasang apa pun. |
| `install.bat -Upgrade` | Memaksa pembaruan ekstensi yang sudah terpasang. |
| `install.bat -Latest` | Menginstal ekstensi menggunakan versi terbaru, bukan versi yang tersimpan dalam backup. |
| `finish-setup.bat` | Menerapkan status ekstensi yang dinonaktifkan setelah Visual Studio Code dijalankan satu kali. |
| `restore.bat` | Memulihkan konfigurasi saja tanpa menginstal ekstensi. |
| `powershell -File scripts\validate.ps1` | Membandingkan konfigurasi komputer saat ini dengan data backup. |
| `powershell -File scripts\scanner.ps1` | Menampilkan hasil pemindaian lingkungan Visual Studio Code. |

## Struktur Folder Project

```text
Extenstion Vcode/
│
├── config/
│   ├── user/
│   │   ├── settings.json
│   │   ├── keybindings.json
│   │   ├── argv.json
│   │   ├── disabled-extensions.json
│   │   ├── snippets/
│   │   └── sounds/
│   │
│   └── extensions/
│       └── Ekstensi lokal/unpacked untuk instalasi ulang
│
├── extensions/
│   ├── extensions.txt
│   ├── extensions.json
│   ├── reports/
│   ├── failed/
│   └── unavailable/
│
├── scripts/
│   ├── scanner
│   ├── collectors
│   ├── backup
│   ├── install
│   ├── validate
│   └── package
│
├── documentation/
│   ├── Panduan instalasi
│   ├── Dokumentasi konfigurasi
│   ├── Panduan migrasi
│   └── Panduan pemecahan masalah
│
├── reports/
│   ├── environment
│   ├── configuration
│   ├── validation
│   └── secret-scan
│
├── backup/
│   └── Snapshot backup berdasarkan tanggal dan waktu
│       serta cadangan konfigurasi sebelum pemulihan
│
└── dist/
    └── Extenstion Vcode.zip
```

## Keamanan

Project ini dilengkapi dengan fitur pemeriksaan informasi sensitif untuk membantu mencegah kebocoran data.

File `scripts/detect-secrets.ps1` berfungsi untuk memindai konfigurasi yang dikumpulkan dan mendeteksi kemungkinan adanya:

- API Key.
- Access Token.
- Password.
- Informasi autentikasi lainnya.

Hasil pemindaian akan disimpan dalam:

```text
reports/secret-scan.md
```

**Penting:** Pemeriksaan ini hanya memberikan laporan atau peringatan. Tidak ada informasi yang secara otomatis dihapus dari file konfigurasi.

Sebelum membagikan file ZIP secara publik, periksa terlebih dahulu hasil pemindaian untuk memastikan tidak ada informasi rahasia yang ikut terbawa.

Jangan pernah mengunggah API Key, token, password, atau informasi sensitif lainnya ke repositori publik GitHub.

## Dokumentasi Lebih Lanjut

Untuk mengetahui penjelasan lebih lengkap mengenai instalasi, konfigurasi, migrasi, dan pemecahan masalah, silakan lihat folder:

```text
documentation/
```

---

**Extenstion Vcode** — Solusi pencadangan, pemulihan, dan migrasi lingkungan Visual Studio Code secara otomatis, praktis, dan konsisten antarperangkat.
