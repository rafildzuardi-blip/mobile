import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/pengguna.dart';
import '../../services/auth_service.dart';
import '../../utils/dialog.dart';
import 'info_bengkel_page.dart';
import 'kelola_booking_page.dart';
import 'kelola_layanan_page.dart';
import 'kelola_pengguna_page.dart';

/// Layar utama ADMIN bengkel.
/// Menu bawah: Booking, Layanan, Info Bengkel, Pengguna.
class AdminScreen extends StatefulWidget {
  final Pengguna pengguna;

  const AdminScreen({super.key, required this.pengguna});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _index = 0;

  static const List<String> _judul = [
    'Kelola Booking',
    'Kelola Layanan',
    'Info Bengkel',
    'Kelola Pengguna',
  ];

  Future<void> _keluar() async {
    final ya = await konfirmasi(
      context,
      judul: 'Keluar',
      isi: 'Keluar dari akun admin ${widget.pengguna.email}?',
      tombolYa: 'Keluar',
    );
    if (ya) await AuthService.keluar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                AppInfo.logo,
                width: 34,
                height: 34,
                errorBuilder: (c, e, s) => const Icon(
                  Icons.build_circle,
                  size: 34,
                  color: AppColors.oranye,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '${AppInfo.nama} Admin',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  '${_judul[_index]} · ${widget.pengguna.nama}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _keluar,
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          const KelolaBookingPage(),
          const KelolaLayananPage(),
          const InfoBengkelPage(),
          KelolaPenggunaPage(adminSaatIni: widget.pengguna),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Booking',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build),
            label: 'Layanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Info Bengkel',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Pengguna',
          ),
        ],
      ),
    );
  }
}
