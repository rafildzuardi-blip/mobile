import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../services/auth_service.dart';
import '../services/booking_service.dart';
import '../utils/dialog.dart';
import '../utils/format.dart';
import '../widgets/kartu_booking.dart';

/// Riwayat booking milik pelanggan yang sedang login.
/// Status diubah oleh admin; pelanggan hanya bisa membatalkan
/// booking yang masih "Menunggu".
class RiwayatPage extends StatelessWidget {
  final List<Booking> daftar;
  final bool memuat;
  final String? error;
  final VoidCallback onBookingBaru;

  const RiwayatPage({
    super.key,
    required this.daftar,
    required this.memuat,
    required this.error,
    required this.onBookingBaru,
  });

  Future<void> _batalkan(BuildContext context, Booking b) async {
    final ya = await konfirmasi(
      context,
      judul: 'Batalkan booking?',
      isi: 'Booking ${b.layanan} untuk ${b.nopol} akan dibatalkan.',
      tombolYa: 'Batalkan',
    );
    if (!ya) return;
    try {
      await BookingService.ubahStatus(b.id, StatusBooking.dibatalkan);
      if (context.mounted) tampilkanPesan(context, 'Booking dibatalkan');
    } catch (e) {
      if (context.mounted) tampilkanPesan(context, AuthService.pesanError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (memuat) return const Center(child: CircularProgressIndicator());

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(error!, textAlign: TextAlign.center),
        ),
      );
    }

    if (daftar.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.history, size: 72, color: Colors.grey),
              const SizedBox(height: 12),
              const Text(
                'Belum ada booking',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Booking servis pertama Anda akan muncul di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onBookingBaru,
                icon: const Icon(Icons.add),
                label: const Text('Booking Sekarang'),
              ),
            ],
          ),
        ),
      );
    }

    final aktif = daftar.where((b) => b.aktif).length;
    final totalBiaya = daftar
        .where((b) => b.status != StatusBooking.dibatalkan)
        .fold<int>(0, (jumlah, b) => jumlah + b.harga);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            KotakRingkasan(label: 'Total', nilai: '${daftar.length}'),
            const SizedBox(width: 8),
            KotakRingkasan(label: 'Aktif', nilai: '$aktif'),
            const SizedBox(width: 8),
            KotakRingkasan(
              label: 'Est. Biaya',
              nilai: formatRupiah(totalBiaya),
              flex: 2,
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final b in daftar)
          KartuBooking(
            booking: b,
            aksi: [
              if (b.status == StatusBooking.menunggu)
                OutlinedButton.icon(
                  onPressed: () => _batalkan(context, b),
                  icon: const Icon(Icons.close),
                  label: const Text('Batalkan'),
                ),
            ],
          ),
      ],
    );
  }
}
