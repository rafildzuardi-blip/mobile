import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_info.dart';
import 'main_screen.dart';
import 'models/pengguna.dart';
import 'pages/admin/admin_screen.dart';
import 'pages/login_page.dart';
import 'services/auth_service.dart';

/// Menentukan halaman pertama:
/// belum login -> Login, role admin -> Admin, role pelanggan -> MainScreen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.perubahanLogin,
      builder: (context, snapLogin) {
        if (snapLogin.connectionState == ConnectionState.waiting) {
          return const _Memuat();
        }
        final user = snapLogin.data;
        if (user == null) return const LoginPage();

        return StreamBuilder<Pengguna?>(
          stream: AuthService.profil(user.uid),
          builder: (context, snapProfil) {
            if (snapProfil.hasError) {
              return _Memuat(
                pesan: AuthService.pesanError(snapProfil.error!),
                bisaKeluar: true,
              );
            }
            if (snapProfil.connectionState == ConnectionState.waiting) {
              return const _Memuat();
            }
            final pengguna = snapProfil.data;
            if (pengguna == null) {
              return const _Memuat(
                pesan: 'Menyiapkan akun...',
                bisaKeluar: true,
              );
            }
            return pengguna.isAdmin
                ? AdminScreen(key: ValueKey(pengguna.uid), pengguna: pengguna)
                : MainScreen(key: ValueKey(pengguna.uid), pengguna: pengguna);
          },
        );
      },
    );
  }
}

class _Memuat extends StatelessWidget {
  final String? pesan;
  final bool bisaKeluar;

  const _Memuat({this.pesan, this.bisaKeluar = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gelap,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AppInfo.logo,
                width: 80,
                height: 80,
                errorBuilder: (c, e, s) => const Icon(
                  Icons.build_circle,
                  size: 80,
                  color: AppColors.oranye,
                ),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: AppColors.oranye),
              if (pesan != null) ...[
                const SizedBox(height: 16),
                Text(
                  pesan!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
              if (bisaKeluar) ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: AuthService.keluar,
                  child: const Text('Keluar'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
