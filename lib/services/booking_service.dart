import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/booking.dart';

/// Baca & tulis data booking di Cloud Firestore (koleksi "bookings").
class BookingService {
  BookingService._();

  static final CollectionReference<Map<String, dynamic>> _ref =
      FirebaseFirestore.instance.collection('bookings');

  /// Pelanggan membuat booking baru.
  static Future<void> tambah(Booking booking) async {
    await _ref.add(booking.toMap());
  }

  /// Booking milik satu pelanggan (real-time), terbaru di atas.
  static Stream<List<Booking>> milikPengguna(String uid) =>
      _ref.where('uid', isEqualTo: uid).snapshots().map((snap) {
        final list = snap.docs.map(Booking.fromDoc).toList();
        list.sort((a, b) => b.dibuatPada.compareTo(a.dibuatPada));
        return list;
      });

  /// Semua booking (khusus admin), terbaru di atas.
  static Stream<List<Booking>> semua() => _ref
      .orderBy('dibuatPada', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(Booking.fromDoc).toList());

  /// Admin: ubah status apa pun. Pelanggan: hanya membatalkan.
  static Future<void> ubahStatus(String id, StatusBooking status) async {
    await _ref.doc(id).update({'status': status.name});
  }

  /// Khusus admin.
  static Future<void> hapus(String id) async {
    await _ref.doc(id).delete();
  }
}
