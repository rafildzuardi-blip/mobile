import 'package:flutter/material.dart';

/// Dialog Ya/Batal. Mengembalikan true jika pengguna menekan tombol Ya.
Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  String tombolYa = 'Ya',
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(tombolYa),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

void tampilkanPesan(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));
}
