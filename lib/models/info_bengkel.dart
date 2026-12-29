import '../app_info.dart';

/// Info bengkel yang tampil di Beranda (Firestore: pengaturan/bengkel).
/// Bisa diubah admin dari halaman "Info Bengkel".
class InfoBengkel {
  final String alamat;
  final String jamBuka;
  final String telepon;
  final String sambutan; // teks di banner Beranda
  final String promo; // kosong = kartu promo tidak ditampilkan

  const InfoBengkel({
    this.alamat = AppInfo.alamat,
    this.jamBuka = AppInfo.jamBuka,
    this.telepon = AppInfo.telepon,
    this.sambutan = AppInfo.sambutan,
    this.promo = '',
  });

  Map<String, dynamic> toMap() => {
        'alamat': alamat,
        'jamBuka': jamBuka,
        'telepon': telepon,
        'sambutan': sambutan,
        'promo': promo,
      };

  /// Jika dokumen belum ada, pakai nilai awal dari AppInfo.
  factory InfoBengkel.fromMap(Map<String, dynamic>? d) => InfoBengkel(
        alamat: d?['alamat'] as String? ?? AppInfo.alamat,
        jamBuka: d?['jamBuka'] as String? ?? AppInfo.jamBuka,
        telepon: d?['telepon'] as String? ?? AppInfo.telepon,
        sambutan: d?['sambutan'] as String? ?? AppInfo.sambutan,
        promo: d?['promo'] as String? ?? '',
      );
}
