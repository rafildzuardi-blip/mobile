import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Pilihan ikon layanan (admin memilih salah satu saat menambah layanan).
const Map<String, IconData> pilihanIkon = {
  'oli': Icons.oil_barrel,
  'tune': Icons.tune,
  'rem': Icons.car_repair,
  'ban': Icons.tire_repair,
  'aki': Icons.battery_charging_full,
  'listrik': Icons.electrical_services,
  'cuci': Icons.local_car_wash,
  'servis': Icons.build,
  'mesin': Icons.settings,
  'ac': Icons.ac_unit,
  'cat': Icons.format_paint,
  'derek': Icons.local_shipping,
};

IconData ikonDari(String key) => pilihanIkon[key] ?? Icons.build;

/// Data layanan bengkel (Firestore: layanan/{id}).
class Layanan {
  final String id;
  final String nama;
  final String deskripsi;
  final String ikonKey;
  final int harga; // rupiah
  final String estimasi; // lama pengerjaan
  final List<String> rincian; // yang didapat pelanggan
  final bool aktif; // false = disembunyikan dari pelanggan
  final int urutan; // urutan tampil

  const Layanan({
    this.id = '',
    required this.nama,
    required this.deskripsi,
    this.ikonKey = 'servis',
    required this.harga,
    required this.estimasi,
    this.rincian = const [],
    this.aktif = true,
    this.urutan = 0,
  });

  IconData get ikon => ikonDari(ikonKey);

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'deskripsi': deskripsi,
        'ikon': ikonKey,
        'harga': harga,
        'estimasi': estimasi,
        'rincian': rincian,
        'aktif': aktif,
        'urutan': urutan,
      };

  factory Layanan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Layanan(
      id: doc.id,
      nama: d['nama'] as String? ?? '',
      deskripsi: d['deskripsi'] as String? ?? '',
      ikonKey: d['ikon'] as String? ?? 'servis',
      harga: (d['harga'] as num?)?.toInt() ?? 0,
      estimasi: d['estimasi'] as String? ?? '',
      rincian: (d['rincian'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      aktif: d['aktif'] as bool? ?? true,
      urutan: (d['urutan'] as num?)?.toInt() ?? 0,
    );
  }
}
