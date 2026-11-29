import 'dart:convert';

import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

/// Mengubah error dari permintaan auth menjadi pesan yang mudah dipahami.
///
/// [failed] adalah kalimat dasar, mis. "Login gagal". Jika server membalas
/// 400 atau 401 dan [rejected] diberikan, [rejected] yang dipakai. Error
/// selain [ApiException] dianggap masalah koneksi (server mati, alamat
/// salah, atau CORS di Chrome).
String authErrorMessage(
  Object error, {
  required String failed,
  String? rejected,
}) {
  if (error is ApiException) {
    final isRejected = error.statusCode == 400 || error.statusCode == 401;
    if (isRejected && rejected != null) {
      return rejected;
    }
    if (error.statusCode == 429) {
      return 'Terlalu banyak percobaan. Coba lagi dalam beberapa menit.';
    }
    if (error.statusCode >= 500) {
      return '$failed: server sedang bermasalah (status ${error.statusCode}). '
          'Coba lagi sebentar lagi.';
    }
    return '$failed (status ${error.statusCode}).';
  }
  return 'Tidak dapat terhubung ke $apiBaseUrl: $error';
}

/// Pesan yang dikirim server di badan respons error (`detail`, `error`,
/// `message`, atau `non_field_errors`), atau `null` jika tidak ada/bukan JSON.
String? apiErrorDetail(ApiException error) {
  try {
    final decoded = jsonDecode(error.message);
    if (decoded is! Map<String, dynamic>) return null;
    for (final key in const ['detail', 'error', 'message']) {
      final value = decoded[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    final nonField = decoded['non_field_errors'];
    if (nonField is List && nonField.isNotEmpty && nonField.first is String) {
      return (nonField.first as String).trim();
    }
  } catch (_) {
    // Badan bukan JSON (mis. halaman HTML dari proxy): tidak ada detail.
  }
  return null;
}
