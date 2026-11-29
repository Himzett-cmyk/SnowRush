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
- [ ] **Tahap 6: Splash Screen & Finishing**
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

  ---

## 6. Penyempurnaan Kontrol & Save Lokal (v2 - Tahap 1)
- **Tombol Kontrol Kiri-Kanan di HUD (`hud_overlay.dart`):**
  - Buat dua tombol sentuh tanpa aset gambar di pojok kiri bawah dan pojok kanan bawah layar (di luar area koridor tengah 54%).
  - Gunakan gaya kotak membulat semi-transparan biru dongker (`#162A45`) dengan garis tepi putih tipis dan ikon panah kiri/kanan agar menyatu dengan tema retro UI.
  - Gunakan deteksi tahan-tekan (`onTapDown`, `onTapUp`, `onTapCancel`) supaya karakter bergerak mulus selama tombol ditahan, serta berikan umpan balik visual (perubahan warna/opasitas) saat ditekan. Kontrol tap layar yang lama tetap dipertahankan.
- **Penyimpanan Lokal Best Score (`shared_preferences`):**
  - Tambahkan paket `shared_preferences` ke `pubspec.yaml`.
  - Muat nilai `best_score` dari penyimpanan lokal saat aplikasi dibuka (default `0` jika belum ada data tersimpan).
  - Saat `Game Over`, bandingkan `score` dengan `bestScore`; jika `score` lebih tinggi, perbarui `bestScore` dan simpan secara permanen ke penyimpanan lokal.
  - Tampilkan nilai `bestScore` yang tersimpan pada `main_menu_overlay.dart` dan `game_over_overlay.dart`.

  ---

## 7. Sistem Audio 8-Bit Otomatis (v2 - Tahap 2)
- **Pembuatan Aset Audio via Skrip Dart:**
  - Buat skrip sementara `tool/generate_audio.dart` (menggunakan `dart:io`, `dart:math`, `dart:typed_data`) dan jalankan via `dart run tool/generate_audio.dart` untuk menghasilkan 4 file audio PCM WAV (22050 Hz, 16-bit mono) di dalam folder `assets/audio/`:
    1. `bgm.wav`: Melodi chiptune 8-bit ceria bertempo cepat dengan bassline berdurasi ~16 detik yang mulus untuk di-loop.
    2. `click.wav`: Efek blip nada tinggi singkat (~0.08 detik) untuk tombol UI.
    3. `hit.wav`: Efek benturan 8-bit kombinasi nada rendah dan noise (~0.25 detik) saat menabrak rintangan.
    4. `gameover.wav`: Urutan 4 nada menurun khas arcade (~0.8 detik) saat nyawa habis.
  - Daftarkan `assets/audio/` di `pubspec.yaml` dan tambahkan package `flame_audio`.
- **Integrasi Audio & Kontrol Mute:**
  - Putar `bgm.wav` secara berulang (`FlameAudio.bgm.play`) saat permainan dimulai/aktif, jeda saat `Pause`, dan hentikan saat `Game Over`.
  - Putar `click.wav` saat menekan tombol menu/pause/restart, `hit.wav` saat kehilangan nyawa, dan `gameover.wav` saat `Game Over`.
  - Tambahkan tombol ikon *Mute / Unmute* di `hud_overlay.dart` dan `main_menu_overlay.dart`, serta simpan status `is_muted` ke `shared_preferences`.