import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/utils/auth_errors.dart';

void main() {
  group('apiErrorDetail', () {
    test('membaca detail, error, dan message', () {
      expect(
        apiErrorDetail(const ApiException(400, '{"detail":"  Salah. "}')),
        'Salah.',
      );
      expect(
        apiErrorDetail(const ApiException(400, '{"error":"Gagal"}')),
        'Gagal',
      );
      expect(
        apiErrorDetail(const ApiException(400, '{"message":"Pesan"}')),
        'Pesan',
      );
    });

    test('membaca non_field_errors', () {
      expect(
        apiErrorDetail(const ApiException(400, '{"non_field_errors":["X"]}')),
        'X',
      );
    });

    test('null jika kosong, bukan JSON, atau bukan objek', () {
      expect(apiErrorDetail(const ApiException(400, '{}')), isNull);
      expect(
        apiErrorDetail(const ApiException(502, '<html>Bad</html>')),
        isNull,
      );
      expect(apiErrorDetail(const ApiException(400, '["a"]')), isNull);
    });
  });
}
