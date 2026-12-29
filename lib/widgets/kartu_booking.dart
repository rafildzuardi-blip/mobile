import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/booking.dart';
import '../models/layanan.dart';
import '../utils/format.dart';

/// Kartu satu booking. Dipakai di Riwayat (pelanggan) dan halaman Admin.
/// [aksi] = tombol-tombol di bagian bawah kartu (boleh kosong).
class KartuBooking extends StatelessWidget {
  final Booking booking;
  final List<Widget> aksi;

  const KartuBooking({super.key, required this.booking, this.aksi = const []});

  @override
  Widget build(BuildContext context) {
    final status = booking.status;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.oranyeMuda,
                  child: Icon(
                    ikonDari(booking.ikonLayanan),
                    color: AppColors.oranye,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.layanan,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('${booking.jenisKendaraan} · ${booking.nopol}'),
                      Text('a.n. ${booking.nama}'),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.event, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${formatTanggal(booking.tanggal)}, ${booking.jam}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (booking.catatan.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Keluhan: ${booking.catatan}',
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Chip(
                  avatar: Icon(status.ikon, size: 16, color: Colors.white),
                  label: Text(status.label),
                  labelStyle: const TextStyle(color: Colors.white),
                  backgroundColor: status.warna,
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                Text(
                  formatRupiah(booking.harga),
                  style: const TextStyle(
                    color: AppColors.oranye,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (aksi.isNotEmpty) ...[
              const Divider(),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: aksi,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kotak angka ringkasan (Total, Aktif, Biaya, dll.).
class KotakRingkasan extends StatelessWidget {
  final String label;
  final String nilai;
  final int flex;

  const KotakRingkasan({
    super.key,
    required this.label,
    required this.nilai,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.gelap,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                nilai,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
