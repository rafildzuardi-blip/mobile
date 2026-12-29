import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/info_bengkel.dart';
import '../../services/auth_service.dart';
import '../../services/pengaturan_service.dart';
import '../../utils/dialog.dart';

/// Admin: ubah info bengkel yang tampil di Beranda pelanggan.
class InfoBengkelPage extends StatefulWidget {
  const InfoBengkelPage({super.key});

  @override
  State<InfoBengkelPage> createState() => _InfoBengkelPageState();
}

class _InfoBengkelPageState extends State<InfoBengkelPage> {
  final _formKey = GlobalKey<FormState>();
  final _alamatCtrl = TextEditingController();
  final _jamCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  final _sambutanCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();

  bool _memuat = true;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  /// Ambil data sekali untuk mengisi form.
  Future<void> _muat() async {
    InfoBengkel info;
    try {
      info = await PengaturanService.info().first;
    } catch (_) {
      info = const InfoBengkel();
    }
    if (!mounted) return;
    _alamatCtrl.text = info.alamat;
    _jamCtrl.text = info.jamBuka;
    _teleponCtrl.text = info.telepon;
    _sambutanCtrl.text = info.sambutan;
    _promoCtrl.text = info.promo;
    setState(() => _memuat = false);
  }

  @override
  void dispose() {
    _alamatCtrl.dispose();
    _jamCtrl.dispose();
    _teleponCtrl.dispose();
    _sambutanCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await PengaturanService.simpan(
        InfoBengkel(
          alamat: _alamatCtrl.text.trim(),
          jamBuka: _jamCtrl.text.trim(),
          telepon: _teleponCtrl.text.trim(),
          sambutan: _sambutanCtrl.text.trim(),
          promo: _promoCtrl.text.trim(),
        ),
      );
      if (mounted) {
        FocusScope.of(context).unfocus();
        tampilkanPesan(context, 'Info bengkel disimpan, Beranda pelanggan diperbarui');
      }
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e));
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  String? _wajib(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    if (_memuat) return const Center(child: CircularProgressIndicator());

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.oranyeMuda,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.oranye),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Data ini tampil di halaman Beranda pelanggan dan '
                    'langsung berubah setelah disimpan.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _sambutanCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Teks Sambutan (banner Beranda)',
              prefixIcon: Icon(Icons.campaign),
              border: OutlineInputBorder(),
            ),
            validator: _wajib,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _promoCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Promo (opsional)',
              hintText: 'contoh: Diskon 20% ganti oli setiap Jumat',
              helperText: 'Kosongkan jika tidak ada promo',
              prefixIcon: Icon(Icons.local_offer),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _jamCtrl,
            decoration: const InputDecoration(
              labelText: 'Jam Operasional',
              prefixIcon: Icon(Icons.access_time),
              border: OutlineInputBorder(),
            ),
            validator: _wajib,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _alamatCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Alamat',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
            validator: _wajib,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _teleponCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Telepon / WhatsApp',
              prefixIcon: Icon(Icons.phone),
              border: OutlineInputBorder(),
            ),
            validator: _wajib,
          ),
          const SizedBox(height: 20),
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
    );
  }
}
