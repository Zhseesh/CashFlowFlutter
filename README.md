<p align="center">
  <img src="assets/icon/icon.png" alt="Logo Cash Flow" width="180" />
</p>

<h1 align="center">Cash Flow</h1>

<p align="center">
  Aplikasi pencatat keuangan pribadi dengan tampilan Neo-Brutalist untuk mengelola dompet, transaksi, anggaran, dan laporan keuangan dalam satu tempat.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/Versi-1.1.5%2B18-FFB400" alt="Versi" />
</p>

---

## Tentang Aplikasi

**Cash Flow** adalah aplikasi mobile berbasis Flutter yang membantu pengguna mencatat pemasukan dan pengeluaran, memantau saldo tiap dompet/tabungan, mengatur batas anggaran per kategori, serta melihat analisis keuangan bulanan dan tahunan. Aplikasi berjalan secara lokal dengan penyimpanan SQLite sehingga data tetap tersedia tanpa koneksi internet.

Antarmuka menggunakan gaya **Neo-Brutalist** dengan warna kontras, border tebal, bayangan offset, serta animasi yang halus dan ekspresif. Aplikasi mendukung dua bahasa (**Bahasa Indonesia** dan **English**) serta mode terang/gelap.

## Fitur Utama

### 💰 Pencatatan & Pengelolaan Keuangan
- Catat transaksi **pemasukan** dan **pengeluaran** lengkap dengan judul, nominal, kategori, tanggal, catatan, dan lampiran bukti transfer.
- Format nominal menggunakan **Rupiah Indonesia** (`IDR 1.000.000,00`).
- Kelola beberapa **dompet/tabungan** dengan nama, ikon, warna, dan saldo awal.
- **Kelola kategori** dalam satu halaman, dengan pilihan tipe Pemasukan/Pengeluaran saat menambah atau mengedit kategori.
- Pencarian transaksi dan filter berdasarkan rentang tanggal di Dashboard.

### 📊 Analisis & Laporan
- **Grafik tahunan** pemasukan dan pengeluaran menggunakan `fl_chart`.
- **Rincian pengeluaran** per kategori dengan progress bar beranimasi.
- **Atur anggaran bulanan** per kategori pengeluaran beserta peringatan saat melebihi batas.
- **Ekspor laporan** ke PDF bulanan dan CSV.
- **Cadangan & pemulihan data** dalam format JSON.

### 🎨 Tampilan & Pengalaman Pengguna
- Desain **Neo-Brutalist** yang konsisten dengan palet warna kuning, hijau, merah, dan cyan.
- **Splash screen animasi** yang bermorfosis ke `BalanceCard` di Dashboard.
- Transisi **Container Transform** dengan kurva fisika `Sprung.overDamped` dari FAB ke form transaksi dan dari tile transaksi ke form edit.
- Animasi angka saldo menggunakan `RollingText` dan animasi bertahap pada daftar transaksi.
- Mode **Terang / Gelap / Ikuti Sistem** di Pengaturan, serta tombol cepat siang/malam di Dashboard.
- Dukungan **Bahasa Indonesia** dan **English**.

### 🔄 Pembaruan Aplikasi
- Cek pembaruan versi terbaru melalui GitHub Releases langsung dari layar Tentang Aplikasi, termasuk unduh dan pasang APK.

## Teknologi

| Kategori | Teknologi |
| --- | --- |
| Framework | Flutter, Dart |
| Penyimpanan lokal | `sqflite`, `shared_preferences` |
| Grafik | `fl_chart` |
| Animasi | `animations`, `sprung`, `rolling_text`, `flutter_staggered_animations` |
| Ikon & tipografi | `lucide_icons_flutter`, `google_fonts` |
| Lokalisasi & format | `flutter_localizations`, `intl` |
| Ekspor & berbagi | `pdf`, `share_plus`, `file_picker`, `open_filex`, layanan CSV internal |
| Jaringan & utilitas | `http`, `url_launcher`, `package_info_plus`, `path_provider` |

## Struktur Proyek

```text
lib/
├── data/          # Repository & helper database SQLite
├── l10n/          # Lokalisasi Bahasa Indonesia & English
├── models/        # Model data: wallet, transaction, category, budget
├── screens/       # Halaman aplikasi (dashboard, analytics, reports, dll.)
├── services/      # Layanan ekspor, lampiran, cadangan, self-update
├── theme/         # Tema & token desain Neo-Brutalist
├── utils/         # Formatter, state aplikasi, theme manager, event
└── widgets/       # Komponen UI reusable (NeoInput, NeoButton, dll.)
assets/
└── icon/          # Logo & ikon aplikasi
```

## Menjalankan Proyek

### Prasyarat
- Flutter SDK `>= 3.14.0`
- Android SDK / perangkat atau emulator Android

### Langkah
```bash
# Ambil dependensi
flutter pub get

# Jalankan aplikasi (debug)
flutter run

# Analisis kode
flutter analyze

# Jalankan pengujian
flutter test

# Build APK release
flutter build apk --release
```

## Ringkasan Perubahan Setelah Commit `1a18ef5`

Commit acuan: `1a18ef5260cabb564035c6da2d29f890cbe940af` (`chore: Release v1.1.4 (#13)`).

Perubahan besar setelah commit tersebut mencakup **42 commit** hingga `d10d350`, ditambah beberapa penyempurnaan yang masih berada di working tree:

### 1. Format Mata Uang Indonesia
- Mengubah format nominal menjadi format Indonesia (`IDR 1.000.000,00`).
- Menambahkan `CurrencyInputFormatter` dan memperbaiki parsing input nominal format Indonesia di form transaksi.
- Memperbaiki validator nominal agar menghapus titik ribuan sebelum parsing.

### 2. Balance Card & Animasi Angka
- Migrasi animasi angka dari `flutter_number_flow` ke `rolling_text`.
- Memisahkan label `IDR` statis dari bagian angka yang dianimasikan.
- Menyempurnakan `BalanceCard`: animasi saat saldo berubah, animasi pada state saldo tersembunyi, perbaikan bug visual, dan durasi `RollingText` disetel ke `900ms`.
- Teks `SALDO SAAT INI` diperbesar menjadi `NeoText.label(14)` tanpa melebihi ukuran nama wallet dan nominal saldo.

### 3. Komponen UI & Animasi
- Memperbaiki bug animasi *ghost click* pada `NeoButton`.
- Menambahkan `SpringOpenContainer` (vendored `OpenContainer`) dengan kurva `Sprung.overDamped`.
- Menerapkan Container Transform 700ms pada FAB → form transaksi dan tile transaksi → form edit.
- Menyempurnakan animasi tekan/tutup FAB agar halus saat kembali ke posisi semula.
- Menambahkan animasi bertahap (*staggered animation*) pada daftar transaksi Dashboard.
- Menambahkan `NeoInput` dengan ikon yang diposisikan `center-left`.
- Menyempurnakan `NeoInput` pada dialog anggaran dengan format mata uang Indonesia serta mengganti teks hardcode dengan l10n (`max_limit_idr`, `budget_of`, `over_budget_prefix`).

### 4. Stabilitas & Performa Dashboard
- Memuat data Dashboard secara paralel dengan record (`getSaldoAwal`, total pemasukan, total pengeluaran, transaksi).
- Menambahkan penjaga request (`_loadRequest`) agar hasil pemuatan lama tidak menimpa data terbaru dan menghilangkan kedipan saat memuat halaman.
- Perbaikan parsing input pada form transaksi.

### 5. Splash Screen & Logo Baru
- Menambahkan `SplashScreen` animasi serta `SplashGate` yang menghubungkan splash ke `BalanceCard` di Dashboard.
- Mengganti logo aplikasi menjadi `assets/icon/icon.png` dan menambahkan `assets/icon/icon_foreground.png`.
- Membuat ulang launcher icon Android (adaptive icon) dengan warna background `#FFB400`.

### 6. Dashboard & Tema
- Menambahkan tombol toggle tema siang/malam di Dashboard (ikon matahari/bulan) yang hanya mengubah antara mode terang dan gelap.
- Menambahkan key l10n `day_mode` dan `night_mode`.
- Pengaturan Tampilan tetap menyediakan opsi `Ikuti Sistem`.

### 7. Redesign Category Management
- Menghapus `TabBar` dan menampilkan seluruh kategori dalam satu halaman.
- Mengelompokkan kategori Pemasukan (ikon hijau `NeoColors.accent`) dan Pengeluaran (ikon merah `NeoColors.secondary`).
- Menambahkan pilihan **Tipe Kategori** di dialog tambah/edit kategori.
- Menambahkan key l10n `category_type` dan `no_categories`.

### 8. Analytics
- Memindahkan teks `GRAFIK TAHUNAN` ke bawah legend Pemasukan/Pengeluaran, rata tengah, dengan ukuran yang sama seperti `RINCIAN PENGELUARAN` (`NeoText.display(14)`).
- Menambahkan `Curves.easeInCubic` untuk transisi keluar dan `Curves.easeOutCubic` untuk transisi masuk grafik.
- Menambahkan animasi progress bar pada rincian pengeluaran per kategori (`TweenAnimationBuilder`, 650ms, `Curves.easeOutCubic`).

### 9. Lain-lain
- Menambahkan key l10n untuk dialog anggaran dan kategori.
- Memperbarui workflow GitHub Actions (`.github/workflows/build.yml`).
- Menambahkan dependensi `animations`, `sprung`, `rolling_text`, `flutter_staggered_animations`, dan `flutter_launcher_icons`.

## Tautan

- **Repositori:** [github.com/Zhseesh/CashFlowFlutter](https://github.com/Zhseesh/CashFlowFlutter)
- **Rilis APK:** [GitHub Releases](https://github.com/Zhseesh/CashFlowFlutter/releases)

---

<p align="center">Dibuat dengan ❤️ menggunakan Flutter</p>
