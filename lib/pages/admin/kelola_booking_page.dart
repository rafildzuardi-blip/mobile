import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/booking.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../utils/dialog.dart';
import '../../utils/format.dart';
import '../../widgets/kartu_booking.dart';

/// Admin: semua booking, dikelompokkan per status (tab).
class KelolaBookingPage extends StatefulWidget {
  const KelolaBookingPage({super.key});

  @override
  State<KelolaBookingPage> createState() => _KelolaBookingPageState();
}

class _KelolaBookingPageState extends State<KelolaBookingPage> {
  late final Stream<List<Booking>> _stream = BookingService.semua();

  @override
  Widget build(BuildContext context) {
    const statusTab = StatusBooking.values;

    return StreamBuilder<List<Booking>>(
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
        final semua = snap.data!;
        int hitung(StatusBooking s) => semua.where((b) => b.status == s).length;

        return DefaultTabController(
          length: statusTab.length + 1,
          child: Column(
            children: [
              Material(
                color: AppColors.gelap,
                child: TabBar(
                  isScrollable: true,
                  labelColor: AppColors.oranye,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: AppColors.oranye,
                  tabs: [
                    Tab(text: 'Semua (${semua.length})'),
                    for (final s in statusTab)
                      Tab(text: '${s.label} (${hitung(s)})'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _DaftarBooking(daftar: semua, tampilkanRingkasan: true),
                    for (final s in statusTab)
                      _DaftarBooking(
                        daftar: semua.where((b) => b.status == s).toList(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DaftarBooking extends StatelessWidget {
  final List<Booking> daftar;
  final bool tampilkanRingkasan;

  const _DaftarBooking({required this.daftar, this.tampilkanRingkasan = false});

  /// Jalankan aksi ke Firestore lalu tampilkan hasilnya.
  Future<void> _jalankan(
    BuildContext context,
    Future<void> Function() aksi,
    String pesanSukses,
  ) async {
    try {
      await aksi();
      if (context.mounted) tampilkanPesan(context, pesanSukses);
    } catch (e) {
      if (context.mounted) tampilkanPesan(context, AuthService.pesanError(e));
    }
  }

  Future<void> _ubah(BuildContext context, Booking b, StatusBooking s) =>
      _jalankan(
        context,
        () => BookingService.ubahStatus(b.id, s),
        '${b.layanan} (${b.nopol}) -> ${s.label}',
      );

  Future<void> _tolak(BuildContext context, Booking b) async {
    final ya = await konfirmasi(
      context,
      judul: 'Tolak booking?',
      isi: 'Booking ${b.layanan} untuk ${b.nopol} akan dibatalkan.',
      tombolYa: 'Tolak',
    );
    if (ya && context.mounted) await _ubah(context, b, StatusBooking.dibatalkan);
  }

  Future<void> _hapus(BuildContext context, Booking b) async {
    final ya = await konfirmasi(
      context,
      judul: 'Hapus booking?',
      isi: 'Data booking ${b.layanan} untuk ${b.nopol} akan dihapus permanen.',
      tombolYa: 'Hapus',
    );
    if (ya && context.mounted) {
      await _jalankan(
        context,
        () => BookingService.hapus(b.id),
        'Booking dihapus',
      );
    }
  }

  /// Tombol yang muncul sesuai status booking.
  List<Widget> _aksi(BuildContext context, Booking b) {
    switch (b.status) {
      case StatusBooking.menunggu:
        return [
          OutlinedButton.icon(
            onPressed: () => _tolak(context, b),
            icon: const Icon(Icons.close),
            label: const Text('Tolak'),
          ),
          FilledButton.icon(
            onPressed: () => _ubah(context, b, StatusBooking.diproses),
            icon: const Icon(Icons.build),
            label: const Text('Proses'),
          ),
        ];
      case StatusBooking.diproses:
        return [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: StatusBooking.selesai.warna,
            ),
            onPressed: () => _ubah(context, b, StatusBooking.selesai),
            icon: const Icon(Icons.check),
            label: const Text('Selesai'),
          ),
        ];
      case StatusBooking.selesai:
      case StatusBooking.dibatalkan:
        return [
          TextButton.icon(
            onPressed: () => _hapus(context, b),
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendapatan = daftar
        .where((b) => b.status == StatusBooking.selesai)
        .fold<int>(0, (jumlah, b) => jumlah + b.harga);
    final menunggu =
        daftar.where((b) => b.status == StatusBooking.menunggu).length;
    final diproses =
        daftar.where((b) => b.status == StatusBooking.diproses).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (tampilkanRingkasan) ...[
          Row(
            children: [
              KotakRingkasan(label: 'Menunggu', nilai: '$menunggu'),
              const SizedBox(width: 8),
              KotakRingkasan(label: 'Diproses', nilai: '$diproses'),
              const SizedBox(width: 8),
              KotakRingkasan(
                label: 'Pendapatan',
                nilai: formatRupiah(pendapatan),
                flex: 2,
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (daftar.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Column(
              children: [
                Icon(Icons.inbox, size: 64, color: Colors.grey),
                SizedBox(height: 8),
                Text(
                  'Tidak ada booking',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        for (final b in daftar) KartuBooking(booking: b, aksi: _aksi(context, b)),
      ],
    );
  }
}
