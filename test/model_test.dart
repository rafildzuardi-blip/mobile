// Pengujian unit: model data (tanpa koneksi Firebase).
// Jalankan: flutter test
import 'package:bengkelku/app_info.dart';
import 'package:bengkelku/data/layanan_awal.dart';
import 'package:bengkelku/models/booking.dart';
import 'package:bengkelku/models/info_bengkel.dart';
import 'package:bengkelku/models/layanan.dart';
import 'package:bengkelku/models/pengguna.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Booking _contohBooking(StatusBooking status) => Booking(
      uid: 'u1',
      nama: 'Rafi',
      jenisKendaraan: 'Motor',
      nopol: 'F 1234 AB',
      layanan: 'Ganti Oli',
      harga: 50000,
      tanggal: DateTime(2026, 11, 23),
      jam: '08.00',
      status: status,
    );

void main() {
  group('Booking', () {
    test('booking menunggu & diproses dihitung aktif', () {
      expect(_contohBooking(StatusBooking.menunggu).aktif, isTrue);
      expect(_contohBooking(StatusBooking.diproses).aktif, isTrue);
    });

    test('booking selesai & dibatalkan tidak aktif', () {
      expect(_contohBooking(StatusBooking.selesai).aktif, isFalse);
      expect(_contohBooking(StatusBooking.dibatalkan).aktif, isFalse);
    });

    test('booking baru berstatus menunggu', () {
      final b = Booking(
        uid: 'u1',
        nama: 'Rafi',
        jenisKendaraan: 'Mobil',
        nopol: 'F 1 A',
        layanan: 'Tune Up',
        harga: 120000,
        tanggal: DateTime(2026, 11, 23),
        jam: '10.00',
      );
      expect(b.status, StatusBooking.menunggu);
      expect(b.toMap()['status'], 'menunggu');
    });
  });

  group('Layanan', () {
    test('kunci ikon dikenal & tidak dikenal', () {
      expect(ikonDari('oli'), Icons.oil_barrel);
      expect(ikonDari('tidak-ada'), Icons.build);
    });

    test('toMap menyimpan semua field', () {
      final map = layananAwal.first.toMap();
      expect(map['nama'], 'Ganti Oli');
      expect(map['harga'], 50000);
      expect(map['aktif'], isTrue);
      expect(map['rincian'], isA<List<String>>());
    });

    test('data awal berisi 8 layanan dengan urutan berbeda', () {
      expect(layananAwal.length, 8);
      expect(layananAwal.map((l) => l.urutan).toSet().length, 8);
    });
  });

  group('InfoBengkel', () {
    test('dokumen kosong memakai nilai awal', () {
      final info = InfoBengkel.fromMap(null);
      expect(info.alamat, AppInfo.alamat);
      expect(info.jamBuka, AppInfo.jamBuka);
      expect(info.promo, '');
    });

    test('data dari Firestore dibaca dengan benar', () {
      final info = InfoBengkel.fromMap({'promo': 'Diskon 20%'});
      expect(info.promo, 'Diskon 20%');
      expect(info.telepon, AppInfo.telepon);
    });
  });

  group('Pengguna', () {
    test('role admin dikenali', () {
      expect(Pengguna.fromMap('a', {'role': 'admin'}).isAdmin, isTrue);
      expect(Pengguna.fromMap('b', {'role': 'pelanggan'}).isAdmin, isFalse);
    });

    test('role kosong dianggap pelanggan', () {
      expect(Pengguna.fromMap('c', {}).role, 'pelanggan');
    });
  });
}
