import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/pengguna.dart';
import '../../services/auth_service.dart';
import '../../utils/dialog.dart';
import '../../widgets/kartu_booking.dart';

/// Admin: daftar akun + ubah role (admin / pelanggan).
class KelolaPenggunaPage extends StatefulWidget {
  final Pengguna adminSaatIni;

  const KelolaPenggunaPage({super.key, required this.adminSaatIni});

  @override
  State<KelolaPenggunaPage> createState() => _KelolaPenggunaPageState();
}

class _KelolaPenggunaPageState extends State<KelolaPenggunaPage> {
  late final Stream<List<Pengguna>> _stream = AuthService.semuaPengguna();

  Future<void> _ubahRole(Pengguna p) async {
    final roleBaru = p.isAdmin ? 'pelanggan' : 'admin';
    final ya = await konfirmasi(
      context,
      judul: p.isAdmin ? 'Jadikan pelanggan?' : 'Jadikan admin?',
      isi: p.isAdmin
          ? '${p.nama} tidak akan bisa lagi mengelola booking dan layanan.'
          : '${p.nama} akan bisa mengelola booking, layanan, info bengkel, '
              'dan pengguna.',
      tombolYa: 'Ya, ubah',
    );
    if (!ya) return;
    try {
      await AuthService.ubahRole(p.uid, roleBaru);
      if (mounted) tampilkanPesan(context, '${p.nama} sekarang $roleBaru');
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pengguna>>(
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
        final jumlahAdmin = daftar.where((p) => p.isAdmin).length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                KotakRingkasan(label: 'Total Akun', nilai: '${daftar.length}'),
                const SizedBox(width: 8),
                KotakRingkasan(label: 'Admin', nilai: '$jumlahAdmin'),
                const SizedBox(width: 8),
                KotakRingkasan(
                  label: 'Pelanggan',
                  nilai: '${daftar.length - jumlahAdmin}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final p in daftar)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        p.isAdmin ? AppColors.gelap : AppColors.oranyeMuda,
                    child: Text(
                      p.nama.isEmpty ? '?' : p.nama[0].toUpperCase(),
                      style: TextStyle(
                        color: p.isAdmin ? Colors.white : AppColors.oranye,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    p.uid == widget.adminSaatIni.uid
                        ? '${p.nama} (Anda)'
                        : p.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${p.email}\n${p.isAdmin ? 'Admin' : 'Pelanggan'}'),
                  isThreeLine: true,
                  trailing: p.uid == widget.adminSaatIni.uid
                      // Admin tidak bisa menurunkan dirinya sendiri
                      ? const Chip(label: Text('Admin'))
                      : TextButton(
                          onPressed: () => _ubahRole(p),
                          child: Text(
                            p.isAdmin ? 'Jadikan Pelanggan' : 'Jadikan Admin',
                          ),
                        ),
                ),
              ),
          ],
        );
      },
    );
  }
}
