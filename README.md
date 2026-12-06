# KopiKita — Aplikasi Pemesanan Kedai Kopi (Flutter)

KopiKita adalah aplikasi mobile untuk pelanggan kedai kopi yang memungkinkan mereka memesan minuman dan makanan langsung dari ponsel tanpa antre di kasir. Pelanggan memilih menu, menyesuaikan pesanan (ukuran, suhu, gula, es, add-on), memasukkannya ke keranjang, lalu mengirim pesanan dan memantau statusnya secara realtime sampai siap diambil. Aplikasi dibangun dengan Flutter dan memakai Firebase (Authentication, Cloud Firestore, Cloud Messaging) sebagai backend. Sisi staf dan admin (kasir, barista, pengelola menu) berada di repo terpisah, `kopikita-web`, dan memakai database Firebase yang sama.

Metode pemesanan yang tersedia ada dua, yaitu **Ambil Sendiri** dan **Makan di Tempat**.

## Fitur

- **Autentikasi**: daftar, masuk, dan lupa kata sandi dengan email dan kata sandi (Firebase Auth).
- **Beranda**: sapaan pengguna, pilihan metode pesan, banner promo, dan daftar "Paling laris" yang realtime.
- **Menu**: katalog produk dari Firestore dengan filter kategori (Kopi, Non-Kopi, Makanan), pencarian, dan favorit. Produk yang ditandai habis oleh staf langsung tampil sebagai habis.
- **Kustomisasi**: ukuran (Large menambah harga), suhu, tingkat gula, es, add-on (Extra shot, Oat milk, Sirup karamel), dan catatan.
- **Keranjang**: ditampilkan sebagai strip di atas navbar, dilengkapi voucher dan ringkasan pajak.
- **Pesanan Aktif**: stepper status realtime dan tombol Batalkan selama pesanan belum dibayar, ditambah notifikasi saat status berubah.
- **Riwayat**: pesanan selesai atau dibatalkan, dikelompokkan per bulan, dengan tombol "Pesan lagi".
- **Akun**: ubah profil dan foto (kamera atau galeri, diunggah ke Cloudinary), ubah kata sandi, pengaturan notifikasi, voucher saya, pengaturan aplikasi, dan keluar.
- **Jarak ke kedai**: kartu di Beranda menghitung jarak dari lokasi pengguna (dengan izin) dan membuka alamat kedai di aplikasi peta.
- **Tersimpan di perangkat**: isi keranjang disimpan di SQLite, dan pengaturan aplikasi di `shared_preferences`, sehingga tidak hilang saat aplikasi ditutup.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Framework | Flutter (Dart SDK `^3.13.2`) |
| State management | `provider` + `ChangeNotifier` (MVVM): satu ViewModel per fitur |
| Autentikasi | `firebase_auth` |
| Database | `cloud_firestore` |
| Notifikasi push | `firebase_messaging` (FCM) |
| REST API | `http`: `LayananCloudinary` (HTTP + JSON), model `UnggahanCloudinary`, `ApiException`; diuji dengan `MockClient` |
| Foto profil dan produk | Cloudinary, `image_picker` (kamera/galeri), `cached_network_image` |
| Lokasi dan peta | `geolocator` (posisi dan izin), `url_launcher` (buka peta) |
| Penyimpanan lokal | `shared_preferences` (pengaturan), `sqflite` (keranjang dan cache produk; di web lewat `sqflite_common_ffi_web`) |
| Format tanggal dan mata uang | `intl` (locale `id_ID`) |

## Struktur Proyek

```
lib/
├── main.dart            # Inisialisasi Firebase, splash, AuthGate, navigasi 4 tab
├── firebase_options.dart# Konfigurasi Firebase hasil FlutterFire CLI
├── seed.dart            # Skrip pengisi data awal Firestore + akun uji
├── config/
│   └── dependensi.dart  # Akar komposisi: satu-satunya tempat memilih implementasi
├── domain/              # Dart murni (tanpa Flutter/Firebase)
│   ├── entities/        #   Produk, CartItem, Pesanan, Voucher, Profil, Notifikasi, MenuConfig, lokasi, FotoDipilih
│   ├── repositories/    #   Kontrak (abstract class) repository
│   ├── use_cases/       #   BuatPesanan, BatalkanPesanan, UbahProfil, PantauStatusPesanan
│   └── hasil.dart       #   Hasil (Berhasil/Gagal) dan Kegagalan
├── data/                # Implementasi kontrak
│   ├── repositories/    #   Firebase Auth, Firestore, FCM, Cloudinary, perangkat_asli (lokasi, kamera/galeri)
│   ├── services/        #   Layanan REST (layanan_cloudinary, respons_json)
│   ├── models/          #   Model JSON dari API (unggahan_cloudinary)
│   └── local/           #   SQLite (database_service, keranjang, cache produk) dan shared_preferences
├── viewmodels/          # ChangeNotifier per fitur: Auth, Cart, Produk, Favorit, Profil,
│                        #   Notifikasi, Pesanan, VoucherSaya, JarakKedai, Settings
├── screens/             # View: Login, Daftar, Beranda, Menu, Cari, Favorit, Kustomisasi,
│                        #   Keranjang, Pesanan, Promo, Notifikasi, Akun, Pengaturan
├── theme/               # Token warna dan tipografi (AppTheme)
└── widgets/             # Komponen UI bersama
kopikita-design/         # Acuan desain (DESIGN.md, screenshot layar, aset)
docs/                    # ARSITEKTUR.md (penjelasan arsitektur lengkap)
test/                    # Tes ViewModel, use case, perangkat, dan repository REST (data palsu / MockClient)
```

## Arsitektur: Clean Architecture + MVVM

```
View (screens/, widgets/) ──watch/read──▶ ViewModel (viewmodels/)
                                              │
                                              ▼
                         Domain: use case + kontrak repository (domain/)
                                              ▲
                                              │ implements
                         Data: Firebase / Cloudinary / SQLite / perangkat (data/)
```

- **Aturan ketergantungan**: `domain/` tidak mengimpor Flutter, Firebase, maupun `data/`. ViewModel dan View hanya mengenal kontrak di `domain/`; tidak ada View yang mengimpor Firebase atau `data/`.
- **View** hanya menampilkan state ViewModel (`context.watch` / `Consumer`) dan meneruskan aksi pengguna. State tampilan murni (tab aktif, isi form, baris terbuka) tetap di widget.
- **ViewModel** memegang state layar (memuat/data/galat lewat `StreamViewModel`) dan memanggil use case atau kontrak repository. Hasilnya kalimat siap tampil, bukan exception.
- **Hasil dan Kegagalan**: repository mengembalikan `Berhasil(nilai)` atau `Gagal(Kegagalan)`, bukan exception. Exception Firebase/HTTP diterjemahkan **sekali** (`data/firebase_kegagalan.dart`, dan di `FotoRepositoryCloudinary` untuk REST) menjadi `Kegagalan` (TanpaKoneksi, TanpaIzin, KredensialSalah, AturanDilanggar, LayananBermasalah, serta kegagalan perangkat seperti IzinDitolak dan IzinDiblokir).
- **REST (Pertemuan 10)**: `LayananCloudinary` hanya mengurus HTTP dan JSON mentah (timeout 15 detik); `FotoRepositoryCloudinary` mengubahnya menjadi model dan `Hasil`.
- **Dependency injection**: semua repository, use case, dan ViewModel dipasang di `config/dependensi.dart` lewat `provider`. ViewModel milik sesi (`buatPenyediaSesi`) dibuat ulang tiap kali akun berganti, sehingga keranjang dan data akun lama tidak terbawa.
- **Penyimpanan lokal (Pertemuan 11)**: pengaturan aplikasi (`AppSettingsRepository`), keranjang (`CartLocalRepository`), dan cache produk (`ProductCacheRepository`) juga berupa kontrak di `domain/`, dengan implementasi di `data/local/`. Detailnya ada di bagian [Penyimpanan Lokal](#penyimpanan-lokal).
- **Fitur perangkat (Pertemuan 13)**: lokasi (`geolocator`), kamera/galeri (`image_picker`), dan Pengaturan HP berada di balik kontrak `domain/repositories/perangkat_repository.dart`; implementasi asli di `data/repositories/perangkat_asli.dart`; dipakai lewat `JarakKedaiViewModel` (kartu jarak di Beranda) dan `ProfilViewModel` (foto profil, izin notifikasi). Izin baru diminta saat fitur dipakai; ditolak/diblokir → pesan + tombol Pengaturan.
- **Pengujian**: karena semua bergantung pada kontrak, tes memakai repository palsu di `test/fakes/` (tanpa Firebase dan internet).

### Pemetaan materi perkuliahan

| Pertemuan | Topik | Di KopiKita |
|---|---|---|
| 9 | State management, MVVM, `provider` | `viewmodels/`, `Consumer`/`context.watch`, `MultiProvider` di `config/dependensi.dart` |
| 10 | Async dan REST API | `LayananCloudinary` + `FotoRepositoryCloudinary`, model JSON, `MockClient` |
| 11 | Penyimpanan lokal | `shared_preferences` (pengaturan), SQLite (keranjang, cache produk) |
| 12 | Clean Architecture | Tiga lapisan, kontrak di `domain/`, `Hasil`/`Kegagalan`, use case, `dependensi.dart`, tes dengan data palsu |
| 13 | Fitur perangkat dan izin | `geolocator`, `image_picker`, `url_launcher`, alur izin sopan |

## Cara Kerja Aplikasi

### 1. Alur layar

Saat aplikasi dibuka, `main.dart` menginisialisasi data tanggal Indonesia dan Firebase, menampilkan splash screen selama dua detik, lalu menyerahkan kendali ke `AuthGate`. `AuthGate` mengikuti `AuthViewModel.status`: bila pengguna belum login ia menampilkan `LoginPage`, dan bila sudah login ia menampilkan `NavigationPage` yang berisi empat tab (Beranda, Menu, Pesanan, Akun). Saat login berhasil, `AuthViewModel` menyalakan use case `PantauStatusPesanan` dan mendaftarkan token FCM perangkat. Saat logout, pemantau dihentikan dan token dihapus.

### 2. Data realtime lewat ViewModel

Hampir semua data dibaca sebagai stream Firestore oleh repository di `lib/data/`, lalu dipegang ViewModel (`ProdukViewModel`, `PesananAktifViewModel`, `ProfilViewModel`, dst.) yang ditonton layar dengan `Consumer`. Karena itu, perubahan yang dilakukan staf atau admin lewat web, misalnya menandai produk habis, mengganti harga, atau mengubah status pesanan, langsung muncul di aplikasi pelanggan tanpa perlu refresh. Satu `ProdukViewModel` dipakai bersama oleh Beranda, Menu, Cari, Favorit, dan Riwayat sehingga katalog cukup dilanggan sekali.

### 3. Dari keranjang sampai pesanan siap

1. Pelanggan membuka produk di Menu atau Beranda, mengatur kustomisasi, lalu menambahkannya ke keranjang. Item dengan pilihan kustomisasi yang sama digabung dan jumlahnya ditambah.
2. Di Keranjang, pelanggan memilih metode pesan dan dapat memasang voucher. Voucher divalidasi ke koleksi `vouchers` (aktif, belum kedaluwarsa, dan memenuhi minimum belanja). Diskon dihitung dari subtotal, lalu pajak (default 10%, dibaca dari `config/menu`) dihitung dari subtotal setelah diskon.
3. Saat checkout, `CartViewModel.checkout()` memanggil use case `BuatPesanan`, lalu `OrderRepositoryFirestore.buat()` menjalankan satu **Firestore transaction** yang memeriksa setiap produk masih ada dan tidak habis, memeriksa ulang voucher, menaikkan nomor antrean di `counters/antrean` (nomor direset tiap hari dan berformat `A-001`), lalu membuat dokumen di `orders` dengan status `menunggu_bayar`. Karena semuanya dalam satu transaction, dua pelanggan tidak akan mendapat nomor antrean yang sama.
4. Pelanggan membayar di kasir. Staf mengubah status melalui web: `dibayar` → `diproses` → `siap` → `selesai`. Setiap perubahan tampil di tab Pesanan sebagai stepper.
5. Use case `PantauStatusPesanan` memantau stream pesanan aktif. Ketika status berubah menjadi dibayar, diproses, atau siap, sebuah dokumen ditulis ke `users/{uid}/notifikasi` sehingga muncul di lonceng Beranda lengkap dengan penanda belum dibaca. Untuk notifikasi saat aplikasi ditutup, `PushRepositoryFcm` menyimpan token FCM di `users/{uid}.fcmTokens` agar `kopikita-web` dapat mengirim push.
6. Pelanggan hanya boleh membatalkan pesanan selama statusnya masih `menunggu_bayar`. Pembatalan dilakukan dengan transaction agar tidak menimpa perubahan staf yang masuk bersamaan.

### 4. Peran pengguna

Setiap akun memiliki field `role` di dokumen `users/{uid}`, yaitu `pelanggan` (default untuk akun baru), `staf`, atau `admin`. Aplikasi ini ditujukan untuk pelanggan; peran staf dan admin dipakai oleh `kopikita-web` dan dicek di Firestore Security Rules.

## Penyimpanan Lokal

Implementasinya ada di `lib/data/local/`; ViewModel hanya mengenal kontrak di `domain/repositories/`.

| Data | Alat | Keterangan |
|---|---|---|
| Pengaturan (tema, metode pesan bawaan, tampilkan produk habis, satuan jarak) | `shared_preferences` (`SharedPreferencesWithCache`) | Dibuat di `main()` sebelum `runApp`; halaman **Akun → Pengaturan** |
| Isi keranjang | SQLite, tabel `cart_items` | Disimpan tiap keranjang berubah, dibaca lagi saat keranjang dibuka, dikosongkan setelah checkout |
| Cache produk dan produk yang baru dilihat | SQLite, tabel `cached_products` dan `recently_viewed` | Repository sudah tersedia; katalog di layar masih dari stream Firestore |

Catatan:

- **Pengaturan belum semuanya berpengaruh.** Nilainya sudah tersimpan dan diingat antar sesi, tetapi tema gelap, metode pesan bawaan, filter produk habis, dan satuan jarak belum dibaca oleh layar lain. Menyambungkannya adalah pengembangan lanjutan.
- **Web:** SQLite di Chrome memakai `sqflite_common_ffi_web` (berkas `web/sqlite3.wasm` dan `web/sqflite_sw.js` sudah ada; bila hilang, jalankan `dart run sqflite_common_ffi_web:setup`). Data web terikat pada port, jadi jalankan selalu dengan `flutter run -d chrome --web-port=8080`.
- Hanya preferensi, keranjang, dan salinan menu yang disimpan lokal. Kata sandi dan token tidak disimpan di sini.

## Fitur Perangkat dan Izin

| Fitur | Paket | Izin | Kontrak → implementasi |
|---|---|---|---|
| Jarak ke kedai | `geolocator` | Lokasi (Android: `ACCESS_COARSE/FINE_LOCATION`; iOS: `NSLocationWhenInUseUsageDescription`) | `LayananLokasi` → `LayananLokasiGeolocator` |
| Foto profil (kamera/galeri) | `image_picker` | iOS: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` | `PemilihFoto` → `PemilihFotoImagePicker` |
| Buka Pengaturan HP | `geolocator` | – | `PengaturanPerangkat` → `PengaturanPerangkatAsli` |
| Buka peta | `url_launcher` | Android: `<queries>` untuk `https` | langsung di `KartuJarakKedai` |
| Notifikasi push | `firebase_messaging` | `POST_NOTIFICATIONS` (Android 13+) | `PushRepository` → `PushRepositoryFcm` |

Alur izin lokasi dibuat sopan: kartu di Beranda lebih dulu menjelaskan manfaat dan privasi, dialog izin baru muncul saat pengguna menekan "Cek jarak ke kedai". Bila lokasi mati, izin ditolak, atau diblokir permanen, kartu menampilkan pesan dan tombol yang sesuai ("Nyalakan Lokasi", "Coba lagi", "Buka Pengaturan"); kembali dari Pengaturan memeriksa ulang otomatis. Pembatalan kamera/galeri tidak dianggap galat. Lokasi hanya dibaca saat tombol ditekan, dipakai untuk menghitung jarak di perangkat, dan tidak dikirim ke server. Semua perilaku ini diuji tanpa HP memakai versi palsu di `test/fakes/perangkat_palsu.dart`.

## Cara Menghubungkan dengan Database

Database yang dipakai adalah **Cloud Firestore** milik project Firebase `kopikita-dev`. Konfigurasinya sudah ada di repo (`lib/firebase_options.dart` dan `android/app/google-services.json`), sehingga untuk menjalankan aplikasi dengan database yang sama Anda tidak perlu menghubungkan apa pun secara manual. Jika Anda ingin memakai project Firebase milik sendiri, ikuti langkah berikut.

### Langkah 1 — Siapkan project Firebase

1. Buka [Firebase Console](https://console.firebase.google.com) lalu buat project baru.
2. Di menu **Build → Authentication**, aktifkan provider **Email/Password**.
3. Di menu **Build → Firestore Database**, buat database. Untuk pengembangan awal Anda dapat memakai *test mode*; untuk penggunaan sebenarnya pasang Security Rules yang membatasi akses berdasarkan `role` (rules final dikelola di repo `kopikita-web`).
4. Di menu **Build → Cloud Messaging**, pastikan FCM aktif bila ingin menguji push notification.

### Langkah 2 — Hubungkan aplikasi Flutter ke project tersebut

Pasang Firebase CLI dan FlutterFire CLI, lalu jalankan konfigurasi dari folder proyek:

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli

firebase login
flutterfire configure
```

Perintah `flutterfire configure` akan memilih project Anda, mendaftarkan aplikasi Android dan Web, lalu menimpa `lib/firebase_options.dart` dan `android/app/google-services.json` dengan konfigurasi milik Anda. Aplikasi memanggil `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` di `main.dart`, jadi tidak ada kode lain yang perlu diubah. Bila Anda memakai package name Android berbeda dari `com.pa.kopikita`, ubah juga `applicationId` di `android/app/build.gradle.kts`.

### Langkah 3 — Isi data awal (seed)

Database yang baru masih kosong, sedangkan aplikasi membutuhkan produk, konfigurasi harga, voucher, dan counter antrean. Skrip `lib/seed.dart` mengisi semuanya sekaligus:

```bash
flutter run -t lib/seed.dart -d chrome
```

Skrip ini membuat atau memperbarui:

- koleksi `products` (menu awal berikut field `urutan`, `rekomendasi`, `habis`),
- dokumen `config/menu` (harga ukuran Large, daftar add-on, dan tarif pajak 10%),
- koleksi `vouchers` (`KOPIKITA20` dan `HEMAT5RB`),
- dokumen `counters/antrean` (nomor antrean harian),
- tiga akun uji beserta dokumen `users/{uid}`.

Skrip ini aman dijalankan berulang kali: produk yang sudah ada tidak kehilangan `gambarUrl`, status `habis`, dan pengaturan lain hasil edit admin, serta nomor antrean tidak direset bila masih di hari yang sama. Setelah pesan "Selesai" muncul, tutup jendelanya.

Akun uji yang dibuat (hanya untuk pengembangan, jangan dipakai di produksi):

| Email | Peran | Kata sandi |
|---|---|---|
| `pelanggan@kopikita.test` | pelanggan | `kopikita123` |
| `staf@kopikita.test` | staf | `kopikita123` |
| `admin@kopikita.test` | admin | `kopikita123` |

### Langkah 4 — Jalankan aplikasi

```bash
flutter pub get
flutter run                 # Android / emulator
flutter run -d chrome       # Web
```

Masuk dengan akun pelanggan di atas, atau daftar akun baru dari layar Daftar. Akun baru otomatis mendapat dokumen `users/{uid}` dengan peran `pelanggan` dan dua voucher awal.

### Skema Firestore

Berikut koleksi yang dipakai aplikasi. Perubahan skema harus dikoordinasikan dengan `kopikita-web` karena kedua aplikasi membaca dan menulis data yang sama.

```
users/{uid}
  nama, email: string
  role: "pelanggan" | "staf" | "admin"
  favorit: [productId]          # produk favorit
  voucher: [kodeVoucher]        # voucher yang dimiliki
  notifikasi: bool
  fcmTokens: [string]           # token push perangkat
  createdAt: timestamp
  └─ notifikasi/{id}            # subkoleksi: judul, pesan, orderId, waktu, dibaca

products/{id}
  nama, deskripsi: string
  harga: int
  kategori: "Kopi" | "Non-Kopi" | "Makanan"
  gambarUrl: string             # URL Cloudinary
  habis: bool
  rekomendasi: bool             # tampil di "Paling laris"
  urutan: int
  suhu, bisaLarge, addOn        # opsi kustomisasi per produk

config/menu
  hargaLarge: int
  addOn: { "Extra shot": 5000, "Oat milk": 6000, "Sirup karamel": 4000 }
  pajak: 0.10

vouchers/{kode}
  info: string
  tipe: "persen" | "potongan"
  nilai: int
  minBelanja: int
  berlakuSampai: timestamp
  aktif: bool

orders/{id}
  uid, nomor ("A-014"), makanDiTempat, nomorMeja
  items: [{ productId, nama, gambarUrl, harga, jumlah, ukuran, suhu, gula, es, addOn, catatan }]
  subtotal, diskon, pajak, total: int
  voucher: string | null
  status: "menunggu_bayar" | "dibayar" | "diproses" | "siap" | "selesai" | "batal"
  createdAt, updatedAt: timestamp

counters/antrean
  tanggal: "2026-10-21"         # nomor direset tiap hari
  nomor: int
```

### Cloudinary (foto)

Foto profil diunggah dari aplikasi ke Cloudinary memakai *unsigned upload preset*. Nilai `cloud name` dan `upload preset` ada di `lib/data/services/layanan_cloudinary.dart` dan harus sama dengan yang dipakai `kopikita-web`. Untuk memakai akun Cloudinary sendiri, buat upload preset bertipe *unsigned* yang mengizinkan folder `foto-profil`, lalu ganti konstanta `_cloudName` dan `_uploadPreset` di file tersebut. URL gambar (`secure_url`) yang dikembalikan Cloudinary disimpan ke Firestore, bukan file gambarnya.

## Menjalankan Pengujian

```bash
flutter test
```

Tes tidak membutuhkan Firebase, internet, maupun perangkat karena memakai data palsu (`test/fakes/`):

- `cart_view_model_test.dart`: subtotal, diskon voucher, pajak, checkout.
- `viewmodels/view_models_test.dart`: `AuthViewModel`, `ProfilViewModel`, `JarakKedaiViewModel`.
- `domain/use_cases/`: use case `BatalkanPesanan`, `BuatPesanan`, `UbahProfil`, `PantauStatusPesanan`.
- `data/`: layanan dan repository REST dengan `MockClient`, serta model JSON.
- `perangkat_test.dart`: jarak, arah, dan pesan izin dengan perangkat palsu.
- `widget_test.dart`: widget test dasar.

## Build APK

```bash
flutter build apk --release
```

Hasilnya berada di `build/app/outputs/flutter-apk/app-release.apk`.

## Pemecahan Masalah

- **"Akses Firestore ditolak. Periksa rules."** — Security Rules belum mengizinkan operasi tersebut atau *test mode* sudah kedaluwarsa. Periksa rules di Firebase Console.
- **Menu kosong setelah login** — database belum di-seed. Jalankan langkah 3.
- **Gagal checkout "Tidak punya izin membuat pesanan"** — rules untuk koleksi `orders` dan `counters` belum mengizinkan pelanggan membuat pesanan.
- **Upload foto gagal** — periksa bahwa upload preset Cloudinary bertipe *unsigned* dan mengizinkan folder `foto-profil`.
- **Pengaturan atau keranjang kosong lagi di Chrome** — port berubah sehingga data web berbeda. Jalankan dengan `--web-port=8080`.
- **SQLite error di Chrome** — jalankan `dart run sqflite_common_ffi_web:setup`, lalu mulai ulang aplikasi.
- **Jarak ke kedai tidak muncul** — nyalakan Lokasi di HP; bila izin ditolak permanen, buka Pengaturan lewat tombol di kartu.
- **Push notification tidak muncul** — pastikan izin notifikasi diberikan (Android 13 ke atas) dan perangkat memiliki Google Play Services.

## Dokumen Lain

- `docs/ARSITEKTUR.md` — penjelasan arsitektur: lapisan, alur data, fitur perangkat dan izin.
- `kopikita-design/design/DESIGN.md` — acuan desain UI (warna, tipografi, komponen, perilaku layar).
- `PEMBAGIAN_TUGAS.md` — pembagian tugas tim dan kontrak data Firestore.
