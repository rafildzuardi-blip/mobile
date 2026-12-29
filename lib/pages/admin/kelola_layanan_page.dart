import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/layanan.dart';
import '../../services/auth_service.dart';
import '../../services/layanan_service.dart';
import '../../utils/dialog.dart';
import '../../utils/format.dart';
import 'form_layanan_page.dart';

/// Admin: daftar layanan + tambah / ubah / aktif-nonaktif.
class KelolaLayananPage extends StatefulWidget {
  const KelolaLayananPage({super.key});

  @override
  State<KelolaLayananPage> createState() => _KelolaLayananPageState();
}

class _KelolaLayananPageState extends State<KelolaLayananPage> {
  late final Stream<List<Layanan>> _stream = LayananService.semua();
  bool _mengisi = false;

  Future<void> _isiDataAwal() async {
    setState(() => _mengisi = true);
    try {
      await LayananService.isiDataAwal();
      if (mounted) tampilkanPesan(context, '8 layanan awal ditambahkan');
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e));
    } finally {
      if (mounted) setState(() => _mengisi = false);
    }
  }

  Future<void> _ubahAktif(Layanan l, bool aktif) async {
    try {
      await LayananService.ubahAktif(l.id, aktif);
      if (mounted) {
        tampilkanPesan(
          context,
          aktif
              ? '${l.nama} ditampilkan ke pelanggan'
              : '${l.nama} disembunyikan dari pelanggan',
        );
      }
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e));
    }
  }

  void _bukaForm({Layanan? layanan, required int urutanBaru}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormLayananPage(layanan: layanan, urutanBaru: urutanBaru),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Layanan>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                AuthService.pesanError(snap.error!),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final daftar = snap.data!;
        final urutanBaru = daftar.isEmpty
            ? 1
            : daftar.map((l) => l.urutan).reduce((a, b) => a > b ? a : b) + 1;

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _bukaForm(urutanBaru: urutanBaru),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Layanan'),
          ),
          body: daftar.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.build, size: 64, color: Colors.grey),
                        const SizedBox(height: 8),
                        const Text(
                          'Belum ada layanan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Isi dengan 8 layanan contoh, atau tambah sendiri.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _mengisi ? null : _isiDataAwal,
                          icon: const Icon(Icons.playlist_add),
                          label: Text(
                            _mengisi ? 'Mengisi...' : 'Isi Layanan Awal',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    const Text(
                      'Ketuk layanan untuk mengubah. Matikan tombol untuk '
                      'menyembunyikan layanan dari pelanggan.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    for (final l in daftar)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () =>
                              _bukaForm(layanan: l, urutanBaru: urutanBaru),
                          leading: CircleAvatar(
                            backgroundColor: l.aktif
                                ? AppColors.oranyeMuda
                                : Colors.grey.shade300,
                            child: Icon(
                              l.ikon,
                              color: l.aktif ? AppColors.oranye : Colors.grey,
                            ),
                          ),
                          title: Text(
                            l.nama,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: l.aktif ? null : Colors.grey,
                            ),
                          ),
                          subtitle: Text(
                            '${formatRupiah(l.harga)} · ± ${l.estimasi}'
                            '${l.aktif ? '' : ' · disembunyikan'}',
                          ),
                          trailing: Switch(
                            value: l.aktif,
                            onChanged: (v) => _ubahAktif(l, v),
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
