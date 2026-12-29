/// Fungsi bantu format angka dan tanggal (tanpa package tambahan).

/// 50000 -> "Rp 50.000"
String formatRupiah(int angka) {
  final s = angka.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}

const List<String> _namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// DateTime -> "Sabtu, 21 November 2026"
String formatTanggal(DateTime t) =>
    '${_namaHari[t.weekday - 1]}, ${t.day} ${_namaBulan[t.month - 1]} ${t.year}';
