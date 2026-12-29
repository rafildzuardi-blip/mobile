import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/info_bengkel.dart';

/// Info bengkel di Firestore (dokumen "pengaturan/bengkel").
class PengaturanService {
  PengaturanService._();

  static final DocumentReference<Map<String, dynamic>> _doc =
      FirebaseFirestore.instance.collection('pengaturan').doc('bengkel');

  static Stream<InfoBengkel> info() =>
      _doc.snapshots().map((s) => InfoBengkel.fromMap(s.data()));

  /// Khusus admin.
  static Future<void> simpan(InfoBengkel info) async {
    await _doc.set(info.toMap());
  }
}
