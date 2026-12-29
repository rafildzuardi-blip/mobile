import 'package:flutter/material.dart';

import '../app_info.dart';
import '../services/auth_service.dart';
import '../utils/dialog.dart';

/// Halaman Masuk / Daftar akun.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _modeDaftar = false;
  bool _sembunyikan = true;
  bool _loading = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (_modeDaftar) {
        await AuthService.daftar(
          nama: _namaCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
      } else {
        await AuthService.masuk(_emailCtrl.text.trim(), _passwordCtrl.text);
      }
      // Berhasil: AuthGate otomatis pindah ke halaman utama.
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _lupaPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      tampilkanPesan(context, 'Isi email terlebih dahulu');
      return;
    }
    try {
      await AuthService.resetPassword(email);
      if (mounted) {
        tampilkanPesan(context, 'Link reset password dikirim ke $email');
      }
    } catch (e) {
      if (mounted) tampilkanPesan(context, AuthService.pesanError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gelap,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      AppInfo.logo,
                      width: 88,
                      height: 88,
                      errorBuilder: (c, e, s) => const Icon(
                        Icons.build_circle,
                        size: 88,
                        color: AppColors.oranye,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    AppInfo.nama,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    AppInfo.tagline,
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _modeDaftar ? 'Daftar Akun' : 'Masuk',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (_modeDaftar) ...[
                              TextFormField(
                                controller: _namaCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Nama Lengkap',
                                  prefixIcon: Icon(Icons.person),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Nama wajib diisi'
                                        : null,
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email),
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Email wajib diisi';
                                }
                                if (!v.contains('@')) {
                                  return 'Format email tidak valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _sembunyikan,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _sembunyikan
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(
                                    () => _sembunyikan = !_sembunyikan,
                                  ),
                                ),
                              ),
                              validator: (v) => (v == null || v.length < 6)
                                  ? 'Password minimal 6 karakter'
                                  : null,
                              onFieldSubmitted: (_) => _kirim(),
                            ),
                            if (!_modeDaftar)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _loading ? null : _lupaPassword,
                                  child: const Text('Lupa password?'),
                                ),
                              ),
                            const SizedBox(height: 12),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: _loading ? null : _kirim,
                              child: _loading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _loading
                                  ? null
                                  : () => setState(
                                        () => _modeDaftar = !_modeDaftar,
                                      ),
                              child: Text(
                                _modeDaftar
                                    ? 'Sudah punya akun? Masuk'
                                    : 'Belum punya akun? Daftar',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
