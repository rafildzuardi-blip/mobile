// Pengujian widget: halaman login (tanpa koneksi Firebase,
// karena yang diuji hanya validasi form dan perpindahan mode).
// Jalankan: flutter test
import 'package:bengkelku/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Form kosong menampilkan pesan validasi', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    final tombolMasuk = find.widgetWithText(FilledButton, 'Masuk');
    await tester.ensureVisible(tombolMasuk);
    await tester.tap(tombolMasuk);
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password minimal 6 karakter'), findsOneWidget);
  });

  testWidgets('Email tanpa @ ditolak', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.enterText(find.byType(TextFormField).at(0), 'rafi.gmail.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    final tombolMasuk = find.widgetWithText(FilledButton, 'Masuk');
    await tester.ensureVisible(tombolMasuk);
    await tester.tap(tombolMasuk);
    await tester.pump();

    expect(find.text('Format email tidak valid'), findsOneWidget);
  });

  testWidgets('Tombol Daftar memunculkan kolom Nama Lengkap', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    expect(find.text('Nama Lengkap'), findsNothing);

    final tautanDaftar = find.text('Belum punya akun? Daftar');
    await tester.ensureVisible(tautanDaftar);
    await tester.tap(tautanDaftar);
    await tester.pump();

    expect(find.text('Daftar Akun'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
  });
}
