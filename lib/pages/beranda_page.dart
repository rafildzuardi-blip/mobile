import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/info_bengkel.dart';
import '../models/layanan.dart';
import '../utils/dialog.dart';
import '../utils/tautan.dart';

class BerandaPage extends StatelessWidget {
  final String namaPengguna;
  final int jumlahAktif;
  final List<Layanan> layanan; // hanya layanan aktif
  final InfoBengkel info; // diatur admin
  final ValueChanged<int> onPindah;
  final ValueChanged<Layanan> onBukaDetail;

  const BerandaPage({
    super.key,
    required this.namaPengguna,
    required this.jumlahAktif,
    required this.layanan,
    required this.info,
    required this.onPindah,
    required this.onBukaDetail,
  });

  /// Buka aplikasi lain; tampilkan pesan jika gagal.
  Future<void> _jalankan(BuildContext context, Future<bool> aksi) async {
    final berhasil = await aksi;
    if (!berhasil && context.mounted) {
      tampilkanPesan(context, 'Tidak dapat membuka aplikasi');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Banner sambutan (teks bisa diubah admin)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [AppColors.gelap, Color(0xFF3E4C59)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $namaPengguna!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                info.sambutan,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => onPindah(2),
                icon: const Icon(Icons.event_available),
                label: const Text('Booking Sekarang'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Promo (muncul hanya jika admin mengisi teks promo)
        if (info.promo.trim().isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.oranye,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_offer, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PROMO',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        info.promo,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Ringkasan booking aktif
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.oranyeMuda,
              child: Icon(Icons.receipt_long, color: AppColors.oranye),
            ),
            title: const Text('Booking Aktif'),
            subtitle: Text(
              jumlahAktif == 0
                  ? 'Belum ada servis yang sedang berjalan'
                  : '$jumlahAktif booking menunggu / sedang diproses',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onPindah(3),
          ),
        ),
        const SizedBox(height: 12),

        // Menu layanan cepat
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Layanan Kami',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => onPindah(1),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        if (layanan.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Layanan belum tersedia',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.8,
            children: [
              for (final l in layanan)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onBukaDetail(l),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.oranyeMuda,
                        child: Icon(l.ikon, color: AppColors.oranye),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l.nama,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        const SizedBox(height: 12),

        // Info bengkel (bisa diubah admin)
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.access_time, color: AppColors.oranye),
                title: const Text('Jam Operasional'),
                subtitle: Text(info.jamBuka),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.location_on, color: AppColors.oranye),
                title: const Text('Alamat'),
                subtitle: Text(info.alamat),
                trailing: IconButton(
                  tooltip: 'Buka di Google Maps',
                  icon: const Icon(Icons.map, color: AppColors.oranye),
                  onPressed: () => _jalankan(context, bukaPeta(info.alamat)),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.phone, color: AppColors.oranye),
                title: const Text('Telepon / WhatsApp'),
                subtitle: Text(info.telepon),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Telepon',
                      icon: const Icon(Icons.call, color: AppColors.oranye),
                      onPressed: () =>
                          _jalankan(context, bukaTelepon(info.telepon)),
                    ),
                    IconButton(
                      tooltip: 'Chat WhatsApp',
                      icon: const Icon(Icons.chat, color: Colors.green),
                      onPressed: () => _jalankan(
                        context,
                        bukaWhatsApp(
                          info.telepon,
                          pesan: 'Halo ${AppInfo.nama}, saya $namaPengguna '
                              'ingin bertanya tentang servis kendaraan.',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
