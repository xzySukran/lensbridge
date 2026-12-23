<p align="center">
  <img src="./assets/readme/hero.svg" width="100%" alt="LensBridge – kamera iPhone jadi webcam PC Windows lewat Safari, tanpa aplikasi di iPhone">
</p>

<p align="center">
  <a href="https://lensbridge.system-project.workers.dev"><img alt="Software" src="https://img.shields.io/badge/software-v2.0.0-4fd1a5?style=flat-square&labelColor=14181e"></a>
  <a href="https://lensbridge-cam.system-project.workers.dev"><img alt="Web kamera" src="https://img.shields.io/badge/web%20kamera-v1.5.1-4fd1a5?style=flat-square&labelColor=14181e"></a>
  <a href="https://lensbridge.system-project.workers.dev"><img alt="Web unduh" src="https://img.shields.io/badge/web%20unduh-v1.2.2-4fd1a5?style=flat-square&labelColor=14181e"></a>
  <img alt="Windows 11" src="https://img.shields.io/badge/Windows-11-8b95a3?style=flat-square&labelColor=14181e">
  <img alt="iOS Safari" src="https://img.shields.io/badge/iOS-15%2B%20Safari-8b95a3?style=flat-square&labelColor=14181e">
  <a href="./LICENSE"><img alt="Lisensi MIT" src="https://img.shields.io/badge/lisensi-MIT-8b95a3?style=flat-square&labelColor=14181e"></a>
</p>

## Tentang

**Masalahnya.** Webcam bawaan laptop umumnya buram dan gelap, sedangkan kamera iPhone jauh lebih bagus tetapi tidak bisa langsung dipakai di Windows. Aplikasi sejenis biasanya mengharuskan pemasangan aplikasi di iPhone, kabel, atau akun, dan sering terasa lambat seperti siaran.

**Solusinya.** LensBridge menjadikan iPhone/iPad webcam Windows **hanya dengan Safari**:

- Pasang satu installer di PC, lalu muncul kamera **LensBridge Camera** di Zoom, Meet, Teams, dan OBS.
- Di iPhone cukup buka halaman web, lalu masukkan **kode + PIN** dari PC. Tidak ada aplikasi, kabel, atau akun.
- Video dikirim **langsung dan terenkripsi** dari iPhone ke PC, dengan delay rendah.
- Resolusi, frame rate, kualitas, *Percantik*, dan *Landscape-kan* diatur dari PC; kontrol kamera pro (zoom, EV, ISO, fokus) tersedia di iPhone.

## Cara kerja

<p align="center">
  <img src="./assets/readme/flow.svg" width="100%" alt="Software PC dan Safari iPhone tersambung ke server signaling Cloudflare untuk pairing; video lalu mengalir langsung dari iPhone ke PC lewat WebRTC dan muncul sebagai LensBridge Camera">
</p>

1. **Software PC → server.** LensBridge tersambung ke server signaling (Cloudflare Worker) dan mendapat **kode**; PIN dibuat di PC.
2. **iPhone → server.** Safari membuka halaman kamera, lalu pengguna mengetik kode + PIN. PC dan iPhone mencocokkan PIN dengan **PAKE**; PIN tidak pernah dikirim, dan server hanya meneruskan pesan terenkripsi.
3. **iPhone → PC.** Video H.264 mengalir **langsung** lewat WebRTC (DTLS-SRTP), tidak melalui server.
4. **PC → aplikasi.** Gambar diproses (Percantik, orientasi) lalu keluar sebagai kamera virtual **LensBridge Camera**.

## Web

| | Website | Repo |
|---|---|---|
| 📱 **Web kamera iPhone/iPad**: dibuka di Safari | [lensbridge-cam.system-project.workers.dev](https://lensbridge-cam.system-project.workers.dev) | [lensbridge-iphone-web](https://github.com/xzySukran/lensbridge-iphone-web) |
| 💻 **Web unduh software Windows** | [lensbridge.system-project.workers.dev](https://lensbridge.system-project.workers.dev) | [lensbridge-download-web](https://github.com/xzySukran/lensbridge-download-web) |

Software PC, driver kamera, installer, dan server signaling ada di repo [lensbridge-system](https://github.com/xzySukran/lensbridge-system).

## Instalasi

### A. Lewat installer (disarankan)

1. Buka **[halaman unduh](https://lensbridge.system-project.workers.dev)** di PC Windows 11, lalu klik **Unduh untuk Windows**.
2. Jalankan `LensBridge-Setup.exe`, klik **Pasang**, dan pilih **Ya** saat Windows meminta izin administrator.
   Bila muncul *Windows melindungi PC Anda*: **Info selengkapnya › Tetap jalankan**.
3. Buka **LensBridge**. Kode, PIN, dan QR akan tampil.
4. Di iPhone, buka **[web kamera](https://lensbridge-cam.system-project.workers.dev)** di Safari (atau pindai QR), masukkan kode + PIN, lalu izinkan kamera.
5. Di Zoom/Meet/OBS, pilih kamera **LensBridge Camera**.

Untuk menghapus: **Pengaturan › Aplikasi › LensBridge › Copot pemasangan**. Uninstaller bisa sekaligus menghapus semua data.

### B. Lewat Git (build sendiri)

Butuh Windows 11, [Git](https://git-scm.com), dan [Rust](https://rustup.rs) (toolchain MSVC).

```powershell
git clone --recursive https://github.com/xzySukran/lensbridge.git
cd lensbridge\system
.\desktop\build-windows.ps1 `
  -Server wss://lensbridge-signal.system-project.workers.dev/ws `
  -Phone  https://lensbridge-cam.system-project.workers.dev/ `
  -Update https://lensbridge.system-project.workers.dev/latest.json
.\target\release\setupinstaller.exe
```

Sudah terlanjur clone tanpa `--recursive`? Jalankan `git submodule update --init`.

## Struktur

Repo ini menyatukan tiga repo mandiri sebagai submodule. Setiap bagian punya versi dan deploy Cloudflare sendiri.

```text
lensbridge/
├── iphone-web/     → lensbridge-iphone-web    (Worker: lensbridge-cam)
├── download-web/   → lensbridge-download-web  (Worker: lensbridge)
├── system/         → lensbridge-system        (Worker: lensbridge-signal + GitHub Release)
└── rilis/          → catatan pembaruan per versi
```

Perubahan dikerjakan di repo komponennya; push otomatis men-deploy. Untuk memperbarui penunjuk submodule di sini, jalankan `./scripts/sync.sh` (atau workflow harian **sync-submodules**).

<details>
<summary><b>Pengaturan GitHub & rilis</b> (untuk pengelola)</summary>

**Secrets** (Settings › Secrets and variables › Actions)

| Secret | iphone-web | download-web | system |
|---|:-:|:-:|:-:|
| `CLOUDFLARE_API_TOKEN` | ✓ | ✓ | ✓ |
| `CLOUDFLARE_ACCOUNT_ID` | ✓ | ✓ | ✓ |
| `DOWNLOAD_WEB_TOKEN` (PAT: *lensbridge-download-web*, Contents read/write) | | | ✓ |
| `SIGN_PFX_BASE64`, `SIGN_PFX_PASSWORD` (opsional, tanda tangan kode) | | | ✓ |

**Variables** (repo system): `LB_SIGNAL_URL`, `LB_PHONE_URL`, `LB_DOWNLOAD_URL`, `IPHONE_WEB_REPO`, `DOWNLOAD_WEB_REPO`.

**Merilis software:** naikkan `VERSION` + `Cargo.toml` dan isi `CHANGELOG.md` di repo system, lalu

```bash
git tag desktop-vX.Y.Z && git push origin desktop-vX.Y.Z
```

GitHub Actions membangun installer, membuat Release, dan memperbarui halaman unduh.
</details>

## Catatan rilis

Riwayat pembaruan ada di folder [`rilis/`](./rilis). Rincian per komponen ada di folder `rilis/` masing-masing repo.

## Lisensi

[MIT](./LICENSE) © 2026 Muhammad Sukran. Berlaku juga untuk ketiga komponennya (software, web kamera, web unduh).

---

<p align="center"><sub>PIN tidak pernah dikirim ke server · video terenkripsi end-to-end · tanpa aplikasi di iPhone</sub></p>
