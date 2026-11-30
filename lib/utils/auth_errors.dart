import 'dart:convert';

import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

// ubah error auth jadi pesan yang gampang dimengerti
// selain ApiException dianggap masalah koneksi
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

// ambil pesan dari body error server, null kalau bukan JSON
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
    // body bukan JSON (mis. HTML dari proxy), tanpa detail
  }
  return null;
}
