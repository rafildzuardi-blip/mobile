import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pengguna.dart';

/// Login, daftar, dan logout memakai Firebase Authentication.
class AuthService {
  AuthService._();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final CollectionReference<Map<String, dynamic>> _users =
      FirebaseFirestore.instance.collection('users');

  /// Berubah setiap kali pengguna login / logout.
  static Stream<User?> get perubahanLogin => _auth.authStateChanges();

  /// Data profil (nama, role) dari Firestore, real-time.
  static Stream<Pengguna?> profil(String uid) =>
      _users.doc(uid).snapshots().map(
            (s) => s.exists ? Pengguna.fromMap(s.id, s.data()!) : null,
          );

  static Future<void> masuk(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Akun baru selalu ber-role 'pelanggan'.
  /// Akun admin dibuat dengan mengubah role di Firebase Console.
  static Future<void> daftar({
    required String nama,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _users.doc(cred.user!.uid).set({
      'nama': nama,
      'email': email,
      'role': 'pelanggan',
      'dibuatPada': FieldValue.serverTimestamp(),
    });
  }

  /// Khusus admin: semua akun, urut nama.
  static Stream<List<Pengguna>> semuaPengguna() => _users.snapshots().map(
        (s) => s.docs.map((d) => Pengguna.fromMap(d.id, d.data())).toList()
          ..sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase())),
      );

  /// Khusus admin: ubah role akun lain ('admin' / 'pelanggan').
  static Future<void> ubahRole(String uid, String role) async {
    await _users.doc(uid).update({'role': role});
  }

  static Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  static Future<void> keluar() => _auth.signOut();

  /// Ubah kode error Firebase menjadi pesan berbahasa Indonesia.
  static String pesanError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Email atau password salah';
        case 'invalid-email':
          return 'Format email tidak valid';
        case 'email-already-in-use':
          return 'Email sudah terdaftar, silakan masuk';
        case 'weak-password':
          return 'Password minimal 6 karakter';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan, coba lagi nanti';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet';
        case 'operation-not-allowed':
          return 'Login Email/Password belum diaktifkan di Firebase';
        default:
          return e.message ?? 'Terjadi kesalahan (${e.code})';
      }
    }
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'Akses ditolak. Periksa Firestore Rules.';
      }
      return e.message ?? 'Terjadi kesalahan (${e.code})';
    }
    return 'Terjadi kesalahan: $e';
  }
}
