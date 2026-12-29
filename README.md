# BengkelKu v1.3.0 (Tugas PPB) — Firebase, 2 Role

Aplikasi layanan bengkel motor & mobil dengan **2 role**:

| Role | Bisa apa |
|---|---|
| **Pelanggan** | Daftar/masuk, lihat layanan & detail, booking servis, lihat riwayat & status (real-time), batalkan booking yang masih "Menunggu" |
| **Admin bengkel** | **Booking**: lihat semua booking, Proses / Tolak / Selesai / Hapus, ringkasan & pendapatan |
| | **Layanan**: tambah, ubah (nama, harga, estimasi, rincian, ikon), sembunyikan / tampilkan, hapus |
| | **Info Bengkel**: ubah teks sambutan, promo, jam buka, alamat, telepon (tampil di Beranda pelanggan) |
| | **Pengguna**: lihat semua akun, jadikan admin / pelanggan |

Data disimpan di **Cloud Firestore**, login memakai **Firebase Authentication** (email + password).
Booking dari HP pelanggan langsung muncul di HP admin, dan perubahan status langsung muncul di HP pelanggan.

---

## A. Setup Firebase (sekali saja)

### 1. Buat project Firebase
1. Buka https://console.firebase.google.com -> **Add project** / **Create a project**
2. Nama project: `bengkelku` (Google Analytics boleh dimatikan) -> Create.

### 2. Aktifkan login Email/Password
**Build > Authentication > Get started > Sign-in method > Email/Password > Enable > Save**

### 3. Buat database Firestore
1. **Build > Firestore Database > Create database**
2. Lokasi: `asia-southeast2 (Jakarta)` -> mode **production** -> Create.
3. Tab **Rules**: hapus isinya, tempel seluruh isi file `firestore.rules`, lalu **Publish**.

### 4. Pasang alat Firebase di laptop (PowerShell)
Butuh Node.js (https://nodejs.org, versi LTS).
```
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```
Jika `flutterfire` tidak dikenali, tambahkan folder ini ke PATH lalu buka ulang terminal:
`%LOCALAPPDATA%\Pub\Cache\bin`

### 5. Hubungkan project Flutter ke Firebase
Di folder project:
```
cd "C:\tugas kelas mobile\bengkelku"
flutter pub add firebase_core firebase_auth cloud_firestore
flutterfire configure
```
- Pilih project `bengkelku`.
- Platform: centang **android** dan **web** (spasi untuk memilih, Enter untuk lanjut).
- Perintah ini membuat file **`lib/firebase_options.dart`** secara otomatis (wajib ada).

### 6. Jalankan
```
flutter clean
flutter pub get
flutter run -d edge
```
(Developer Mode Windows harus tetap ON.)

---

## B. Membuat akun Admin
1. Jalankan aplikasi, **Daftar** akun baru, misalnya `admin@bengkelku.com`.
2. Buka Firebase Console > **Firestore Database > Data > users** > pilih dokumen akun tersebut.
3. Ubah field **role** dari `pelanggan` menjadi `admin` -> Update.
4. Aplikasi otomatis berpindah ke layar Admin (tidak perlu login ulang).

Akun pelanggan cukup daftar lewat aplikasi seperti biasa.

---

## B2. Update dari v1.2 ke v1.3
1. Salin isi folder `lib/` dari zip ke project (TIMPA file, JANGAN hapus folder `lib`
   karena `lib/firebase_options.dart` milikmu ada di sana).
2. Firebase Console > Firestore > **Rules**: tempel ulang isi `firestore.rules` yang baru > **Publish**.
   (Rules lama belum mengizinkan koleksi `layanan` dan `pengaturan`.)
3. `flutter run -d edge`, login admin > menu **Layanan** > klik **Isi Layanan Awal**.

## C. Struktur Data Firestore
```
users/{uid}
  nama, email, role ('pelanggan' | 'admin'), dibuatPada

layanan/{id}
  nama, deskripsi, ikon, harga, estimasi, rincian (array), aktif, urutan

pengaturan/bengkel
  sambutan, promo, jamBuka, alamat, telepon

bookings/{id}
  uid, nama, jenisKendaraan, nopol, layanan, ikonLayanan, harga,
  tanggal, jam, catatan, status ('menunggu' | 'diproses' | 'selesai' | 'dibatalkan'),
  dibuatPada
```

## D. Alur Status
```
Pelanggan booking -> MENUNGGU --(admin: Proses)--> DIPROSES --(admin: Selesai)--> SELESAI
                         |
                         +--(admin: Tolak / pelanggan: Batalkan)--> DIBATALKAN
```

## E. Struktur Kode
```
lib/
├── main.dart                    # inisialisasi Firebase + tema
├── firebase_options.dart        # DIBUAT OLEH "flutterfire configure"
├── auth_gate.dart               # pilih halaman: Login / Admin / Pelanggan
├── main_screen.dart             # layar pelanggan (AppBar, Drawer, menu bawah)
├── app_info.dart                # identitas aplikasi, anggota, data layanan
├── data/layanan_awal.dart       # 8 layanan contoh (diisi admin sekali klik)
├── models/
│   ├── booking.dart             # model Booking + enum StatusBooking
│   ├── layanan.dart             # model Layanan + pilihan ikon
│   ├── info_bengkel.dart        # model info bengkel (Beranda)
│   └── pengguna.dart            # model Pengguna (role)
├── services/
│   ├── auth_service.dart        # login, daftar, logout, profil, role
│   ├── booking_service.dart     # CRUD booking
│   ├── layanan_service.dart     # CRUD layanan
│   └── pengaturan_service.dart  # info bengkel
├── utils/  format.dart, dialog.dart
├── widgets/ app_drawer.dart, kartu_booking.dart
└── pages/
    ├── login_page.dart
    ├── beranda_page.dart, layanan_page.dart, detail_layanan_page.dart
    ├── booking_page.dart, riwayat_page.dart, tentang_page.dart
    └── admin/
        ├── admin_screen.dart          # menu bawah admin
        ├── kelola_booking_page.dart
        ├── kelola_layanan_page.dart
        ├── form_layanan_page.dart
        ├── info_bengkel_page.dart
        └── kelola_pengguna_page.dart
firestore.rules                  # aturan keamanan (tempel di Console)
```

## F. Masalah yang Sering Muncul
| Pesan | Solusi |
|---|---|
| `firebase_options.dart` not found | Jalankan `flutterfire configure` (langkah A.5) |
| Login Email/Password belum diaktifkan | Langkah A.2 |
| Akses ditolak. Periksa Firestore Rules | Tempel `firestore.rules` lalu Publish (A.3) |
| Stuck di "Menyiapkan akun..." | Dokumen `users/{uid}` tidak ada; daftar ulang dengan email lain |
| Layanan kosong di sisi pelanggan | Login admin > Layanan > "Isi Layanan Awal" |
| Admin: "Akses ditolak" di menu Layanan/Info | Rules belum diperbarui (langkah B2.2) |
| Admin melihat "query requires an index" | Klik link di pesan error untuk membuat index, tunggu 1-2 menit |
