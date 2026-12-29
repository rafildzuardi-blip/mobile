import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_info.dart';
import '../../models/layanan.dart';
import '../../services/auth_service.dart';
import '../../services/layanan_service.dart';
import '../../utils/dialog.dart';

/// Admin: form tambah / ubah layanan.
/// [layanan] null = tambah baru, terisi = ubah.
class FormLayananPage extends StatefulWidget {
  final Layanan? layanan;
  final int urutanBaru;

  const FormLayananPage({super.key, this.layanan, required this.urutanBaru});

  @override
  State<FormLayananPage> createState() => _FormLayananPageState();
}

class _FormLayananPageState extends State<FormLayananPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _deskripsiCtrl;
  late final TextEditingController _hargaCtrl;
  late final TextEditingController _estimasiCtrl;
  late final TextEditingController _rincianCtrl;
  late String _ikon;
  late bool _aktif;
  bool _menyimpan = false;

  bool get _modeUbah => widget.layanan != null;

  @override
  void initState() {
    super.initState();
    final l = widget.layanan;
    _namaCtrl = TextEditingController(text: l?.nama ?? '');
    _deskripsiCtrl = TextEditingController(text: l?.deskripsi ?? '');
    _hargaCtrl = TextEditingController(text: l == null ? '' : '${l.harga}');
    _estimasiCtrl = TextEditingController(text: l?.estimasi ?? '');
    _rincianCtrl = TextEditingController(text: l?.rincian.join('\n') ?? '');
    _ikon = l?.ikonKey ?? 'servis';
    _aktif = l?.aktif ?? true;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _deskripsiCtrl.dispose();
    _hargaCtrl.dispose();
    _estimasiCtrl.dispose();
    _rincianCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final data = Layanan(
      nama: _namaCtrl.text.trim(),
      deskripsi: _deskripsiCtrl.text.trim(),
      ikonKey: _ikon,
      harga: int.parse(_hargaCtrl.text.trim()),
      estimasi: _estimasiCtrl.text.trim(),
      // satu baris = satu poin rincian
      rincian: _rincianCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      aktif: _aktif,
      urutan: widget.layanan?.urutan ?? widget.urutanBaru,
    );

    setState(() => _menyimpan = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (_modeUbah) {
        await LayananService.ubah(widget.layanan!.id, data);
      } else {
        await LayananService.tambah(data);
      }
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _modeUbah ? '${data.nama} diperbarui' : '${data.nama} ditambahkan',
          ),
        ),
      );
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e));
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _hapus() async {
    final l = widget.layanan!;
    final ya = await konfirmasi(
      context,
      judul: 'Hapus layanan?',
      isi: 'Layanan ${l.nama} akan dihapus. Booking lama tetap tersimpan. '
          'Jika hanya ingin menyembunyikan sementara, matikan "Tampilkan ke '
          'pelanggan".',
      tombolYa: 'Hapus',
    );
    if (!ya || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await LayananService.hapus(l.id);
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text('${l.nama} dihapus')));
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Layanan' : 'Tambah Layanan'),
        actions: [
          if (_modeUbah)
            IconButton(
              tooltip: 'Hapus layanan',
              icon: const Icon(Icons.delete_outline),
              onPressed: _hapus,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Layanan',
                hintText: 'contoh: Servis AC Mobil',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _deskripsiCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Singkat',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Deskripsi wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hargaCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Harga',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Isi harga';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _estimasiCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Estimasi Waktu',
                      hintText: '45 menit',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _rincianCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Rincian Pekerjaan',
                hintText: 'Tulis satu poin per baris',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ikon',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in pilihanIkon.entries)
                  ChoiceChip(
                    label: Icon(
                      e.value,
                      color: _ikon == e.key ? Colors.white : AppColors.oranye,
                    ),
                    selected: _ikon == e.key,
                    selectedColor: AppColors.oranye,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _ikon = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tampilkan ke pelanggan'),
              subtitle: const Text('Matikan untuk menyembunyikan sementara'),
              value: _aktif,
              onChanged: (v) => setState(() => _aktif = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.save),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
