import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Status sebuah booking servis.
enum StatusBooking {
  menunggu('Menunggu', Color(0xFFF57C00), Icons.schedule),
  diproses('Diproses', Color(0xFF1976D2), Icons.build),
  selesai('Selesai', Color(0xFF388E3C), Icons.check_circle),
  dibatalkan('Dibatalkan', Color(0xFF757575), Icons.cancel);

  final String label;
  final Color warna;
  final IconData ikon;

  const StatusBooking(this.label, this.warna, this.ikon);
}

/// Model data booking servis (disimpan di Firestore: bookings/{id}).
class Booking {
  final String id;
  final String uid; // pemilik booking (pelanggan)
  final String nama;
  final String jenisKendaraan; // Motor / Mobil
  final String nopol;
  final String layanan;
  final String ikonLayanan; // kunci ikon, lihat pilihanIkon
  final int harga;
  final DateTime tanggal;
  final String jam;
  final String catatan;
  final StatusBooking status;
  final DateTime dibuatPada;

  Booking({
    this.id = '',
    required this.uid,
    required this.nama,
    required this.jenisKendaraan,
    required this.nopol,
    required this.layanan,
    this.ikonLayanan = 'servis',
    required this.harga,
    required this.tanggal,
    required this.jam,
    this.catatan = '',
    this.status = StatusBooking.menunggu,
    DateTime? dibuatPada,
  }) : dibuatPada = dibuatPada ?? DateTime.now();

  bool get aktif =>
      status == StatusBooking.menunggu || status == StatusBooking.diproses;

  /// Data yang dikirim ke Firestore saat booking dibuat.
  Map<String, dynamic> toMap() => {
        'uid': uid,
        'nama': nama,
        'jenisKendaraan': jenisKendaraan,
        'nopol': nopol,
        'layanan': layanan,
        'ikonLayanan': ikonLayanan,
        'harga': harga,
        'tanggal': Timestamp.fromDate(tanggal),
        'jam': jam,
        'catatan': catatan,
        'status': status.name,
        'dibuatPada': FieldValue.serverTimestamp(),
      };

  /// Membuat objek Booking dari dokumen Firestore.
  factory Booking.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Booking(
      id: doc.id,
      uid: d['uid'] as String? ?? '',
      nama: d['nama'] as String? ?? '',
      jenisKendaraan: d['jenisKendaraan'] as String? ?? '',
      nopol: d['nopol'] as String? ?? '',
      layanan: d['layanan'] as String? ?? '',
      ikonLayanan: d['ikonLayanan'] as String? ?? 'servis',
      harga: (d['harga'] as num?)?.toInt() ?? 0,
      tanggal: (d['tanggal'] as Timestamp?)?.toDate() ?? DateTime.now(),
      jam: d['jam'] as String? ?? '',
      catatan: d['catatan'] as String? ?? '',
      status: StatusBooking.values.asNameMap()[d['status']] ??
          StatusBooking.menunggu,
      // serverTimestamp bisa null sesaat sebelum tersimpan di server
      dibuatPada: (d['dibuatPada'] as Timestamp?)?.toDate(),
    );
  }
}
