// Pengujian unit: fungsi format angka & tanggal.
// Jalankan: flutter test
import 'package:bengkelku/utils/format.dart';
import 'package:bengkelku/utils/tautan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatRupiah', () {
    test('ribuan diberi titik', () {
      expect(formatRupiah(50000), 'Rp 50.000');
      expect(formatRupiah(150000), 'Rp 150.000');
    });

    test('jutaan diberi dua titik', () {
      expect(formatRupiah(1500000), 'Rp 1.500.000');
    });

    test('angka kecil tanpa titik', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(999), 'Rp 999');
    });
  });

  group('formatTanggal', () {
    test('menampilkan nama hari dan bulan Indonesia', () {
      expect(formatTanggal(DateTime(2026, 11, 23)), 'Senin, 23 November 2026');
      expect(formatTanggal(DateTime(2026, 8, 17)), 'Senin, 17 Agustus 2026');
    });
  });

  group('nomorWhatsApp', () {
    test('awalan 0 diganti 62 dan tanda strip dibuang', () {
      expect(nomorWhatsApp('0812-3456-7890'), '6281234567890');
    });

    test('nomor yang sudah berawalan 62 tidak diubah', () {
      expect(nomorWhatsApp('+62 812 3456 7890'), '6281234567890');
    });
  });
}
