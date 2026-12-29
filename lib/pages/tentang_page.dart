import 'package:flutter/material.dart';

import '../app_info.dart';

/// Halaman "Tentang": identifikasi aplikasi + kelompok (dengan foto).
class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ===== IDENTIFIKASI APLIKASI =====
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    AppInfo.logo,
                    width: 96,
                    height: 96,
                    errorBuilder: (c, e, s) => const Icon(
                      Icons.build_circle,
                      size: 96,
                      color: AppColors.oranye,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  AppInfo.nama,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const Text(
                  AppInfo.tagline,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Chip(label: Text('Versi ${AppInfo.versi}')),
                const SizedBox(height: 8),
                const Text(AppInfo.deskripsi, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Card(
          child: Column(
            children: [
              _InfoTile(Icons.apps, 'Nama Aplikasi', AppInfo.nama),
              _InfoTile(Icons.new_releases, 'Versi', AppInfo.versi),
              _InfoTile(Icons.category, 'Kategori', AppInfo.kategori),
              _InfoTile(Icons.phone_android, 'Platform', AppInfo.platform),
              _InfoTile(Icons.school, 'Mata Kuliah', AppInfo.mataKuliah),
              _InfoTile(Icons.calendar_today, 'Tahun', AppInfo.tahun),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ===== KELOMPOK =====
        const Text(
          'Tim Pengembang - ${AppInfo.kelompok}',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const Text(
          '${AppInfo.kelas}, ${AppInfo.kampus}',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.82,
          children: [
            for (final a in daftarAnggota) _KartuAnggota(anggota: a),
          ],
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            '© ${AppInfo.tahun} ${AppInfo.nama}',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String nilai;

  const _InfoTile(this.ikon, this.label, this.nilai);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(ikon, color: AppColors.oranye),
      title: Text(label),
      trailing: Text(
        nilai,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _KartuAnggota extends StatelessWidget {
  final Anggota anggota;

  const _KartuAnggota({required this.anggota});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.oranye,
              ),
              child: ClipOval(
                child: Image.asset(
                  anggota.foto,
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    width: 84,
                    height: 84,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.person, size: 48),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              anggota.nama,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              anggota.npm,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
