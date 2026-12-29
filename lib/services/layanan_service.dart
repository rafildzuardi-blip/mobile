import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/layanan_awal.dart';
import '../models/layanan.dart';

/// CRUD layanan di Firestore (koleksi "layanan").
/// Semua yang login bisa membaca; hanya admin yang bisa menulis.
class LayananService {
  LayananService._();

  static final CollectionReference<Map<String, dynamic>> _ref =
      FirebaseFirestore.instance.collection('layanan');

  /// Semua layanan (aktif & nonaktif), urut sesuai field "urutan".
  static Stream<List<Layanan>> semua() => _ref
      .orderBy('urutan')
      .snapshots()
      .map((snap) => snap.docs.map(Layanan.fromDoc).toList());

  static Future<void> tambah(Layanan layanan) async {
    await _ref.add(layanan.toMap());
  }

  static Future<void> ubah(String id, Layanan layanan) async {
    await _ref.doc(id).update(layanan.toMap());
  }

  static Future<void> ubahAktif(String id, bool aktif) async {
    await _ref.doc(id).update({'aktif': aktif});
  }

  static Future<void> hapus(String id) async {
    await _ref.doc(id).delete();
  }

  /// Masukkan 8 layanan awal sekaligus.
  static Future<void> isiDataAwal() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final l in layananAwal) {
      batch.set(_ref.doc(), l.toMap());
    }
    await batch.commit();
  }
}
