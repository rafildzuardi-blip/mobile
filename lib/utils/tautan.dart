import 'package:url_launcher/url_launcher.dart';

/// Membuka aplikasi lain dari BengkelKu (package url_launcher):
/// WhatsApp, telepon, dan Google Maps.

/// "0812-3456-7890" -> "6281234567890" (format nomor WhatsApp internasional)
String nomorWhatsApp(String telepon) {
  final angka = telepon.replaceAll(RegExp(r'[^0-9]'), '');
  if (angka.startsWith('0')) return '62${angka.substring(1)}';
  return angka;
}

Future<bool> bukaWhatsApp(String telepon, {String pesan = ''}) => _buka(
      Uri.https(
        'wa.me',
        '/${nomorWhatsApp(telepon)}',
        pesan.isEmpty ? null : {'text': pesan},
      ),
    );

Future<bool> bukaTelepon(String telepon) => _buka(
      Uri(scheme: 'tel', path: telepon.replaceAll(RegExp(r'[^0-9+]'), '')),
    );

Future<bool> bukaPeta(String alamat) => _buka(
      Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': alamat,
      }),
    );

Future<bool> _buka(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
