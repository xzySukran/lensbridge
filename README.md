# LensBridge – repo induk

Kamera iPhone/iPad jadi webcam Windows lewat Safari. Repo ini **menautkan tiga repo mandiri** sebagai git submodule. Setiap bagian punya repo, versi, dan deploy Cloudflare-nya sendiri, jadi tidak pernah saling bertabrakan.

| Folder (submodule) | Repo | Isi | Deploy |
|---|---|---|---|
| `iphone-web/` | [lensbridge-iphone-web](https://github.com/xzySukran/lensbridge-iphone-web) | Halaman kamera iPhone/iPad | Worker `lensbridge-cam` |
| `download-web/` | [lensbridge-download-web](https://github.com/xzySukran/lensbridge-download-web) | Halaman unduh `setupinstaller.exe` | Worker `lensbridge` |
| `system/` | [lensbridge-system](https://github.com/xzySukran/lensbridge-system) | Server signaling, software PC, driver, installer | Worker `lensbridge-signal` + GitHub Release |

## Mengambil semuanya sekaligus

```bash
git clone --recursive https://github.com/xzySukran/lensbridge.git
# sudah terlanjur clone tanpa --recursive:
git submodule update --init
```

## Cara kerja sehari-hari

1. Kerjakan perubahan **di repo komponennya**: masuk ke folder `iphone-web/`, `download-web/`, atau `system/`, lalu commit dan push seperti repo biasa. Push itu langsung men-deploy komponen tersebut (GitHub Actions di repo masing-masing).
2. Repo induk mencatat versi komponen yang sedang dipakai bersama. Perbarui catatannya dengan:
   ```bash
   ./scripts/sync.sh
   ```
   Workflow `sync-submodules` juga melakukannya otomatis setiap hari.

## Bagaimana ketiga repo saling terhubung

| Hubungan | Lewat |
|---|---|
| Halaman iPhone → server signaling | `iphone-web/public/js/config.js` (`SIGNAL_URL`) |
| Software PC → signaling, halaman iPhone, halaman unduh | variabel `LB_*` di repo **lensbridge-system** (dibakar ke installer) |
| Rilis software → halaman unduh | `lensbridge-system` mengirim `repository_dispatch` ke `lensbridge-download-web`, yang memperbarui `latest.json` lalu deploy |
| Uji e2e sistem ↔ kode JS halaman iPhone | CI `lensbridge-system` mengambil repo `lensbridge-iphone-web` |
| Kontrak protokol | `PROTOCOL_VERSION` harus sama di `system/crates/lb-protocol` dan `iphone-web/public/js/config.js` |

## Pengaturan GitHub per repo

**Secrets** (Settings › Secrets and variables › Actions):

| Secret | iphone-web | download-web | system |
|---|:-:|:-:|:-:|
| `CLOUDFLARE_API_TOKEN` (template "Edit Cloudflare Workers") | ✓ | ✓ | ✓ |
| `CLOUDFLARE_ACCOUNT_ID` | ✓ | ✓ | ✓ |
| `DOWNLOAD_WEB_TOKEN` (fine-grained PAT: repo *lensbridge-download-web*, izin **Contents: Read and write**) | | | ✓ |

**Variables** (hanya repo `lensbridge-system`; ganti `AKUN` dengan subdomain workers.dev Anda):

| Variable | Nilai |
|---|---|
| `LB_SIGNAL_URL` | `wss://lensbridge-signal.AKUN.workers.dev/ws` |
| `LB_PHONE_URL` | `https://lensbridge-cam.AKUN.workers.dev/` |
| `LB_DOWNLOAD_URL` | `https://lensbridge.AKUN.workers.dev/` |
| `IPHONE_WEB_REPO` | `xzySukran/lensbridge-iphone-web` |
| `DOWNLOAD_WEB_REPO` | `xzySukran/lensbridge-download-web` |

Semua ini diisi otomatis oleh `publish-github.sh` bila GitHub CLI tersedia.

## Merilis software PC

Di repo `lensbridge-system`: naikkan `VERSION` dan `version` di `Cargo.toml`, isi `CHANGELOG.md`, lalu:

```bash
git tag desktop-v1.0.1 && git push origin desktop-v1.0.1
```

GitHub Actions kemudian membuat `setupinstaller.exe`, membuat Release, dan memicu `lensbridge-download-web` untuk memperbarui halaman unduh.
