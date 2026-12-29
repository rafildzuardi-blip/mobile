import 'dart:async';

import 'package:flutter/material.dart';

import 'app_info.dart';
import 'models/booking.dart';
import 'models/info_bengkel.dart';
import 'models/layanan.dart';
import 'models/pengguna.dart';
import 'pages/beranda_page.dart';
import 'pages/booking_page.dart';
import 'pages/detail_layanan_page.dart';
import 'pages/layanan_page.dart';
import 'pages/riwayat_page.dart';
import 'pages/tentang_page.dart';
import 'services/auth_service.dart';
import 'services/booking_service.dart';
import 'services/layanan_service.dart';
import 'services/pengaturan_service.dart';
import 'utils/dialog.dart';
import 'widgets/app_drawer.dart';

/// Indeks halaman (dipakai di menu bawah dan drawer).
class Halaman {
  static const int beranda = 0;
  static const int layanan = 1;
  static const int booking = 2;
  static const int riwayat = 3;
  static const int tentang = 4;
}

/// Layar utama PELANGGAN: AppBar + Drawer + Bottom Navigation.
class MainScreen extends StatefulWidget {
  final Pengguna pengguna;

  const MainScreen({super.key, required this.pengguna});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = Halaman.beranda;

  // Kunci untuk mengakses form booking (mengisi layanan otomatis).
  final _bookingKey = GlobalKey<BookingPageState>();

  // Data booking milik pelanggan ini, diperbarui real-time dari Firestore.
  StreamSubscription<List<Booking>>? _langganan;
  List<Booking> _bookingSaya = [];
  bool _memuat = true;
  String? _error;

  // Data layanan & info bengkel (diatur admin), real-time.
  StreamSubscription<List<Layanan>>? _langgananLayanan;
  List<Layanan> _layanan = [];
  bool _memuatLayanan = true;
  StreamSubscription<InfoBengkel>? _langgananInfo;
  InfoBengkel _info = const InfoBengkel();

  static const List<String> _judul = [
    'Beranda',
    'Layanan',
    'Booking Servis',
    'Riwayat Booking',
    'Tentang',
  ];

  @override
  void initState() {
    super.initState();
    _langganan = BookingService.milikPengguna(widget.pengguna.uid).listen(
      (list) => setState(() {
        _bookingSaya = list;
        _memuat = false;
        _error = null;
      }),
      onError: (Object e) => setState(() {
        _memuat = false;
        _error = AuthService.pesanError(e);
      }),
    );
    _langgananLayanan = LayananService.semua().listen(
      (list) => setState(() {
        _layanan = list.where((l) => l.aktif).toList(); // sembunyikan nonaktif
        _memuatLayanan = false;
      }),
      onError: (Object e) => setState(() => _memuatLayanan = false),
    );
    _langgananInfo = PengaturanService.info().listen(
      (info) => setState(() => _info = info),
      onError: (Object e) {},
    );
  }

  @override
  void dispose() {
    _langganan?.cancel();
    _langgananLayanan?.cancel();
    _langgananInfo?.cancel();
    super.dispose();
  }

  int get _jumlahAktif => _bookingSaya.where((b) => b.aktif).length;

  void _pindah(int i) => setState(() => _index = i);

  void _bukaDetail(Layanan layanan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailLayananPage(
          layanan: layanan,
          onBooking: _bookingLayanan,
        ),
      ),
    );
  }

  void _bookingLayanan(String namaLayanan) {
    _bookingKey.currentState?.pilihLayanan(namaLayanan);
    _pindah(Halaman.booking);
  }

  Future<void> _keluar() async {
    final ya = await konfirmasi(
      context,
      judul: 'Keluar',
      isi: 'Yakin ingin keluar dari akun ${widget.pengguna.email}?',
      tombolYa: 'Keluar',
    );
    if (ya) await AuthService.keluar(); // AuthGate kembali ke halaman login
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      BerandaPage(
        namaPengguna: widget.pengguna.nama,
        jumlahAktif: _jumlahAktif,
        layanan: _layanan,
        info: _info,
        onPindah: _pindah,
        onBukaDetail: _bukaDetail,
      ),
      LayananPage(
        layanan: _layanan,
        memuat: _memuatLayanan,
        onBukaDetail: _bukaDetail,
      ),
      BookingPage(
        key: _bookingKey,
        pengguna: widget.pengguna,
        layanan: _layanan,
        onLihatRiwayat: () => _pindah(Halaman.riwayat),
      ),
      RiwayatPage(
        daftar: _bookingSaya,
        memuat: _memuat,
        error: _error,
        onBookingBaru: () => _pindah(Halaman.booking),
      ),
      const TentangPage(),
    ];

    return Scaffold(
      // ===== APPBAR =====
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
                  AppInfo.nama,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  _judul[_index],
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Booking aktif',
            onPressed: () => _pindah(Halaman.riwayat),
            icon: Badge(
              isLabelVisible: _jumlahAktif > 0,
              label: Text('$_jumlahAktif'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Menu',
            onSelected: (value) {
              if (value == 'tentang') {
                _pindah(Halaman.tentang);
              } else if (value == 'bantuan') {
                tampilkanPesan(
                  context,
                  'Hubungi bengkel: ${_info.telepon} · ${_info.alamat}',
                );
              } else if (value == 'keluar') {
                _keluar();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'bantuan',
                child: ListTile(
                  leading: Icon(Icons.help_outline),
                  title: Text('Bantuan'),
                ),
              ),
              PopupMenuItem(
                value: 'tentang',
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Tentang'),
                ),
              ),
              PopupMenuItem(
                value: 'keluar',
                child: ListTile(
                  leading: Icon(Icons.logout, color: Colors.red),
                  title: Text('Keluar'),
                ),
              ),
            ],
          ),
        ],
      ),

      // ===== NAVIGASI: DRAWER =====
      drawer: AppDrawer(
        pengguna: widget.pengguna,
        indexAktif: _index,
        onPilih: (i) {
          Navigator.pop(context); // tutup drawer
          _pindah(i);
        },
        onKeluar: () {
          Navigator.pop(context);
          _keluar();
        },
      ),

      body: IndexedStack(index: _index, children: pages),

      // ===== NAVIGASI: BOTTOM NAVIGATION =====
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _pindah,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build),
            label: 'Layanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Booking',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'Tentang',
          ),
        ],
      ),
    );
  }
}
