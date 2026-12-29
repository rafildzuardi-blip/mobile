import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/layanan.dart';
import '../utils/format.dart';

class LayananPage extends StatelessWidget {
  final List<Layanan> layanan; // hanya layanan aktif
  final bool memuat;
  final ValueChanged<Layanan> onBukaDetail;

  const LayananPage({
    super.key,
    required this.layanan,
    required this.memuat,
    required this.onBukaDetail,
  });

  @override
  Widget build(BuildContext context) {
    if (memuat) return const Center(child: CircularProgressIndicator());

    if (layanan.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.build, size: 64, color: Colors.grey),
              SizedBox(height: 8),
              Text(
                'Layanan belum tersedia',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: layanan.length,
      separatorBuilder: (context, i) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final l = layanan[i];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            onTap: () => onBukaDetail(l),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: CircleAvatar(
              backgroundColor: AppColors.oranyeMuda,
              child: Icon(l.ikon, color: AppColors.oranye),
            ),
            title: Text(
              l.nama,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${l.deskripsi}\n± ${l.estimasi}'),
            isThreeLine: true,
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatRupiah(l.harga),
                  style: const TextStyle(
                    color: AppColors.oranye,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        );
      },
    );
  }
}
