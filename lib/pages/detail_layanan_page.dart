import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/layanan.dart';
import '../utils/format.dart';

/// Halaman rincian sebuah layanan + tombol booking.
class DetailLayananPage extends StatelessWidget {
  final Layanan layanan;
  final ValueChanged<String> onBooking;

  const DetailLayananPage({
    super.key,
    required this.layanan,
    required this.onBooking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail ${layanan.nama}')),
      body: ListView(
        children: [
          // Header
          Container(
            width: double.infinity,
            color: AppColors.gelap,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.oranye,
                  child: Icon(layanan.ikon, size: 44, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  layanan.nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  layanan.deskripsi,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info harga & waktu
                Row(
                  children: [
                    Expanded(
                      child: _KotakInfo(
                        ikon: Icons.payments,
                        label: 'Estimasi Biaya',
                        nilai: formatRupiah(layanan.harga),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KotakInfo(
                        ikon: Icons.timer,
                        label: 'Estimasi Waktu',
                        nilai: layanan.estimasi,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Yang Anda Dapatkan',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final r in layanan.rincian)
                        ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                          title: Text(r),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '* Harga belum termasuk suku cadang jika ada penggantian.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),

      // Tombol booking di bagian bawah
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () {
              Navigator.pop(context); // kembali ke halaman utama
              onBooking(layanan.nama); // buka form booking
            },
            icon: const Icon(Icons.event_available),
            label: const Text('Booking Layanan Ini'),
          ),
        ),
      ),
    );
  }
}

class _KotakInfo extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String nilai;

  const _KotakInfo({
    required this.ikon,
    required this.label,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.oranyeMuda,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: AppColors.oranye),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(
            nilai,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
