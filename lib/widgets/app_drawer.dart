import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/pengguna.dart';

class AppDrawer extends StatelessWidget {
  final Pengguna pengguna;
  final int indexAktif;
  final ValueChanged<int> onPilih;
  final VoidCallback onKeluar;

  const AppDrawer({
    super.key,
    required this.pengguna,
    required this.indexAktif,
    required this.onPilih,
    required this.onKeluar,
  });

  @override
  Widget build(BuildContext context) {
    const menu = [
      (Icons.home, 'Beranda'),
      (Icons.build, 'Layanan'),
      (Icons.event_note, 'Booking Servis'),
      (Icons.history, 'Riwayat Booking'),
      (Icons.info, 'Tentang'),
    ];

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
            color: AppColors.gelap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        AppInfo.logo,
                        width: 52,
                        height: 52,
                        errorBuilder: (c, e, s) => const Icon(
                          Icons.build_circle,
                          size: 52,
                          color: AppColors.oranye,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      AppInfo.nama,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  pengguna.nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  pengguna.email,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (var i = 0; i < menu.length; i++)
                  ListTile(
                    leading: Icon(menu[i].$1),
                    title: Text(menu[i].$2),
                    selected: indexAktif == i,
                    selectedColor: AppColors.oranye,
                    onTap: () => onPilih(i),
                  ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Keluar'),
                  onTap: onKeluar,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Versi ${AppInfo.versi}',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
