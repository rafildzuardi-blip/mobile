/// Data akun pengguna (disimpan di Firestore: users/{uid}).
class Pengguna {
  final String uid;
  final String nama;
  final String email;
  final String role; // 'pelanggan' atau 'admin'

  const Pengguna({
    required this.uid,
    required this.nama,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory Pengguna.fromMap(String uid, Map<String, dynamic> data) => Pengguna(
        uid: uid,
        nama: data['nama'] as String? ?? '',
        email: data['email'] as String? ?? '',
        role: data['role'] as String? ?? 'pelanggan',
      );
}
