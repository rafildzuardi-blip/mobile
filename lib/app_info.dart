import 'package:flutter/material.dart';

/// Warna tema aplikasi (nuansa bengkel: abu gelap + oranye).
class AppColors {
  static const Color gelap = Color(0xFF1F2933);
  static const Color oranye = Color(0xFFF57C00);
  static const Color oranyeMuda = Color(0xFFFFE0B2);
  static const Color latar = Color(0xFFF4F5F7);
}

/// ===== IDENTITAS APLIKASI =====
class AppInfo {
  static const String nama = 'BengkelKu';
  static const String tagline = 'Servis Kendaraan Jadi Mudah';
  static const String versi = '1.4.0';
  static const String kategori = 'Layanan Otomotif / Bengkel';
  static const String platform = 'Android (Flutter)';
  static const String deskripsi =
      'BengkelKu adalah aplikasi layanan bengkel motor dan mobil. '
      'Pengguna dapat melihat daftar layanan servis beserta estimasi '
      'harganya, melakukan booking jadwal servis tanpa harus mengantre, '
      'dan memantau status servis secara real-time. Admin bengkel '
      'mengelola booking yang masuk melalui akun admin.';
  static const String logo = 'assets/images/logo.png';

  static const String mataKuliah = 'PPB';
  static const String kelompok = 'Kelompok 8'; // ganti sesuai nomor kelompok
  static const String kelas = 'Informatika - Kelas IF B';
  static const String kampus = 'Universitas Suryakancana';
  static const String tahun = '2026';

  // Nilai awal info bengkel (bisa diubah admin dari aplikasi).
  static const String alamat = 'Jl. Raya Cianjur No. 10, Cianjur';
  static const String jamBuka = 'Senin - Sabtu, 08.00 - 17.00 WIB';
  static const String telepon = '0812-3456-7890';
  static const String sambutan =
      'Kendaraan bermasalah? Booking servis sekarang tanpa antre.';
}

/// ===== DATA ANGGOTA KELOMPOK =====
class Anggota {
  final String nama;
  final String npm;
  final String foto;

  const Anggota({required this.nama, required this.npm, required this.foto});
}

// Ganti nama, NPM, dan foto sesuai anggota kelompok.
// Anggota kelompok (foto di assets/images/kelompok/).
const List<Anggota> daftarAnggota = [
  Anggota(
    nama: 'Rafi Ladzuardi Pangestu',
    npm: '5520124059',
    foto: 'assets/images/kelompok/anggota1.jpg',
  ),
  Anggota(
    nama: 'Samuel Sandy Vilotion Sitorus',
    npm: '5520124061',
    foto: 'assets/images/kelompok/anggota2.jpg',
  ),
  Anggota(
    nama: 'Dude Rezky Triadie',
    npm: '5520124037',
    foto: 'assets/images/kelompok/anggota3.jpg',
  ),
];
