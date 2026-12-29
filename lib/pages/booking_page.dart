import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/booking.dart';
import '../models/layanan.dart';
import '../models/pengguna.dart';
import '../services/auth_service.dart';
import '../services/booking_service.dart';
import '../utils/format.dart';

class BookingPage extends StatefulWidget {
  final Pengguna pengguna;
  final List<Layanan> layanan; // hanya layanan aktif
  final VoidCallback onLihatRiwayat;

  const BookingPage({
    super.key,
    required this.pengguna,
    required this.layanan,
    required this.onLihatRiwayat,
  });

  @override
  State<BookingPage> createState() => BookingPageState();
}

/// State dibuat publik supaya halaman detail layanan
/// bisa memilihkan layanan lewat GlobalKey.
class BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _nopolCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  String _jenis = 'Motor';
  String? _layanan;
  DateTime? _tanggal;
  String? _jam;
  bool _mengirim = false;

  static const List<String> _daftarJam = ['08.00', '10.00', '13.00', '15.00'];

  @override
  void initState() {
    super.initState();
    _namaCtrl.text = widget.pengguna.nama; // isi otomatis dari akun
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nopolCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Layanan? _cari(String nama) {
    for (final l in widget.layanan) {
      if (l.nama == nama) return l;
    }
    return null;
  }

  /// Dipanggil dari luar (halaman detail layanan).
  void pilihLayanan(String nama) => setState(() => _layanan = nama);

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 30)),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    if (_layanan == null) {
      _pesan('Pilih jenis layanan terlebih dahulu');
      return;
    }
    if (_tanggal == null) {
      _pesan('Pilih tanggal servis terlebih dahulu');
      return;
    }
    if (_jam == null) {
      _pesan('Pilih jam servis terlebih dahulu');
      return;
    }

    final layanan = _cari(_layanan!);
    if (layanan == null) {
      _pesan('Layanan sudah tidak tersedia, pilih layanan lain');
      setState(() => _layanan = null);
      return;
    }
    final booking = Booking(
      uid: widget.pengguna.uid,
      nama: _namaCtrl.text.trim(),
      jenisKendaraan: _jenis,
      nopol: _nopolCtrl.text.trim().toUpperCase(),
      layanan: layanan.nama,
      ikonLayanan: layanan.ikonKey,
      harga: layanan.harga,
      tanggal: _tanggal!,
      jam: _jam!,
      catatan: _catatanCtrl.text.trim(),
    );

    setState(() => _mengirim = true);
    try {
      await BookingService.tambah(booking);
    } catch (e) {
      if (mounted) _pesan(AuthService.pesanError(e));
      return;
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
    if (!mounted) return;

    // Kosongkan form
    _formKey.currentState!.reset();
    _namaCtrl.text = widget.pengguna.nama;
    _nopolCtrl.clear();
    _catatanCtrl.clear();
    setState(() {
      _jenis = 'Motor';
      _layanan = null;
      _tanggal = null;
      _jam = null;
    });
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking ${booking.layanan} berhasil dibuat'),
        action: SnackBarAction(
          label: 'LIHAT',
          onPressed: widget.onLihatRiwayat,
        ),
      ),
    );
  }

  Widget _judul(String teks) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(
          teks,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final layanan = _layanan == null ? null : _cari(_layanan!);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Isi data booking servis',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Nama pemilik
          TextFormField(
            controller: _namaCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama Pemilik',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
          ),

          // Jenis kendaraan
          _judul('Jenis Kendaraan'),
          Wrap(
            spacing: 8,
            children: [
              for (final j in ['Motor', 'Mobil'])
                ChoiceChip(
                  label: Text(j),
                  avatar: Icon(
                    j == 'Motor' ? Icons.two_wheeler : Icons.directions_car,
                    size: 18,
                  ),
                  selected: _jenis == j,
                  onSelected: (_) => setState(() => _jenis = j),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Nomor polisi
          TextFormField(
            controller: _nopolCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Nomor Polisi',
              hintText: 'contoh: F 1234 AB',
              prefixIcon: Icon(Icons.pin),
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Nomor polisi wajib diisi';
              }
              if (v.trim().length < 4) return 'Nomor polisi tidak valid';
              return null;
            },
          ),

          // Layanan
          _judul('Jenis Layanan'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final l in widget.layanan)
                ChoiceChip(
                  label: Text(l.nama),
                  selected: _layanan == l.nama,
                  onSelected: (_) => setState(() => _layanan = l.nama),
                ),
            ],
          ),
          if (widget.layanan.isEmpty)
            const Text(
              'Belum ada layanan tersedia',
              style: TextStyle(color: Colors.grey),
            ),
          if (layanan != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Estimasi biaya ${formatRupiah(layanan.harga)} · ± ${layanan.estimasi}',
                style: const TextStyle(
                  color: AppColors.oranye,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          // Tanggal
          _judul('Tanggal Servis'),
          OutlinedButton.icon(
            onPressed: _pilihTanggal,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              _tanggal == null ? 'Pilih Tanggal' : formatTanggal(_tanggal!),
            ),
          ),

          // Jam
          _judul('Jam Servis'),
          Wrap(
            spacing: 8,
            children: [
              for (final j in _daftarJam)
                ChoiceChip(
                  label: Text(j),
                  selected: _jam == j,
                  onSelected: (_) => setState(() => _jam = j),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Catatan keluhan
          TextFormField(
            controller: _catatanCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Keluhan / Catatan (opsional)',
              hintText: 'contoh: mesin brebet saat digas',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),

          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: _mengirim ? null : _kirim,
            icon: _mengirim
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            label: Text(_mengirim ? 'Mengirim...' : 'Kirim Booking'),
          ),
        ],
      ),
    );
  }
}
