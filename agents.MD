# AGENTS.md - Panduan Pengembangan Game "Snow Rush"

## 1. Profil Proyek
- **Judul:** Snow Rush (2D Endless Skiing Mobile Game)
- **Tech Stack:** Flutter + Flame Engine (Android, Orientasi Landscape & Fullscreen)
- **Gaya Visual:** Retro Pixel Art

## 2. Aturan Arsitektur & Mekanik (JANGAN DIUBAH/DIRUSAK)
- **Perspektif Gerak:** Karakter pemain berada di area atas-tengah layar menghadap ke bawah. Background salju (`SnowBackground`) dan rintangan (`Obstacle`) bergerak dari **bawah ke atas** secara sinkron.
- **Koridor Lintasan (Playable Area):** Area gerak pemain dan *spawn* rintangan terkunci di **54% bagian tengah layar** (`trackWidthRatio = 0.54`) agar karakter tidak menabrak tebing di sisi kiri-kanan background.
- **Aturan Rintangan:** Rintangan muncul di jalur virtual dalam koridor tengah dan **wajib selalu menyisakan minimal 1 jalur kosong** agar bisa dilewati pemain.
- **Kesulitan Dinamis:** Kecepatan (`currentSpeed`) meningkat bertahap seiring waktu hingga batas maksimal, dengan jumlah rintangan menyesuaikan skor.

## 3. Panduan Desain UI (Flame Overlays)
- Gunakan **Flame Overlays** yang menumpuk langsung di atas `GameWidget` (jangan gunakan `Navigator.push` antar-halaman).
- **Palet Warna:**
  - Kotak panel menu/pop-up: Biru Dongker Gelap semi-transparan (`#162A45`) dengan garis tepi putih/biru muda agar kontras di atas salju.
  - Tombol aksi utama (*Play, Resume, Play Again*): Oranye cerah (`#F59E0B`).
- **Tipografi:** Gunakan font bergaya retro arcade (seperti `Press Start 2P` atau `VT323` via `google_fonts`).

## 4. Peta Jalan Sisa Pengerjaan (Kerjakan Bertahap Satu per Satu)
- [x] Tahap 1 - 4: Setup Landscape, Background Parallax, Kontrol Pemain, Koridor 54%, Spawner Rintangan, Hitbox, Skor, & Peningkatan Kecepatan.
- [ ] **Tahap 5 (Fokus Saat Ini): 4 Layar UI Utama**
  - Daftarkan folder `assets/images/logo/` secara eksplisit di `pubspec.yaml`.
  - `main_menu_overlay.dart`: Tampilkan logo `Image.asset('assets/images/logo/logo.png')` di bagian atas-tengah (dengan fallback teks "SNOW RUSH" jika gagal muat), Best Score, tombol "PLAY", dan petunjuk kecil "Tap Kiri / Kanan untuk Menghindar" (background salju tetap bergerak di belakang, rintangan belum muncul).
  - `hud_overlay.dart`: Skor berjalan di pojok kiri atas dan tombol Pause (`||`) di pojok kanan atas.
  - `pause_overlay.dart`: Kotak "PAUSED", tombol "RESUME", dan tombol "RESTART".
  - `game_over_overlay.dart`: Kotak "GAME OVER", Skor Akhir, Best Score, tombol "PLAY AGAIN", dan tombol "MAIN MENU".
- [x] **Tahap 6: Splash Screen & Finishing**
  - Buat `splash_overlay.dart` (layar pembuka 2.5 detik) berlatar biru dongker gelap (`#162A45`) yang menampilkan `Image.asset('assets/images/logo/logo.png')` di tengah layar sebelum otomatis masuk ke Main Menu.
  - Lakukan pembersihan kode (*cleanup* & pengecekan warning) sebelum proses *build* APK.

  ---

## 5. Tambahan Sistem Baru (Upgrade Gameplay)
- **Aset Ikon Nyawa:** Gunakan `assets/images/ui/heart.png` (pastikan folder `assets/images/ui/` terdaftar di `pubspec.yaml`; rapikan nama file jika ekstensi ganda).
- **Sistem 3 Nyawa & Kebal Sementara:**
  - Pemain mulai dengan **3 nyawa (`lives = 3`)** dan di-reset kembali ke 3 saat *Restart* / *Play Again*.
  - Saat menabrak rintangan: nyawa berkurang 1, rintangan yang tertabrak langsung dihapus agar tidak memicu tabrakan ganda, dan pemain mendapat **status kebal (invincible) selama 1.5 detik** dengan efek sprite berkedip.
  - Selama `lives > 0`, permainan tidak berhenti dan **skor (`score`) tetap terus bertambah**. *Game Over* hanya muncul saat `lives == 0`.
- **Tampilan Nyawa di HUD:** Tampilkan 3 ikon hati di `hud_overlay.dart` (di samping atau tepat di bawah kotak skor pojok kiri atas) tanpa menutupi area tengah layar. Nyawa yang hilang diredupkan transparansinya.
- **Gelombang Rintangan Semakin Masif:**
  - Bagi koridor tengah 54% (`trackWidthRatio = 0.54`) menjadi **5 jalur virtual (`laneCount = 5`)**.
  - Semakin lama bermain / semakin tinggi skor, interval *spawn* makin cepat (menyusut bertahap dari `1.4` detik hingga batas minimum `0.55` detik) dan jumlah rintangan per gelombang meningkat bertahap dari 1 hingga maksimal **4 rintangan sekaligus**—**wajib selalu menyisakan minimal 1 jalur kosong** agar tetap bisa dilewati.
