import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:myportofolio_mobile/config.dart';

/// Fungsi yang mengembalikan ID token Google, atau `null` jika pengguna
/// membatalkan. Dibuat sebagai tipe agar bisa diganti palsu di test.
typedef GoogleIdTokenProvider = Future<String?> Function();

/// Login Google tidak bisa dijalankan (belum dikonfigurasi atau platform
/// tidak didukung). [message] aman ditampilkan langsung ke pengguna.
class GoogleAuthUnavailable implements Exception {
  const GoogleAuthUnavailable(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Membuka pemilih akun Google di Android/iOS dan mengambil ID token-nya.
class GoogleAuthService {
  const GoogleAuthService._();

  static bool _initialized = false;

  static const MethodChannel _signing = MethodChannel('myportofolio/signing');

  /// SHA-1 sertifikat penandatangan APK yang sedang berjalan, atau `null`.
  static Future<String?> appSha1() async {
    try {
      return await _signing.invokeMethod<String>('sha1');
    } catch (_) {
      return null;
    }
  }

  /// Menambahkan package name dan SHA-1 aplikasi ini ke [reason], supaya bisa
  /// langsung didaftarkan di OAuth client Android (Google Cloud Console).
  static Future<String> _withAppIdentity(String reason) async {
    final sha1 = await appSha1();
    final text =
        '$reason\nPackage: $androidPackageName\n'
        'SHA-1: ${sha1 ?? '(tidak terbaca)'}\n'
        'Daftarkan keduanya di OAuth client Android (project Google Cloud '
        'yang sama dengan Web client).';
    debugPrint('[GoogleSignIn] $text');
    return text;
  }

  static Future<String?> getIdToken() async {
    if (kIsWeb) {
      throw const GoogleAuthUnavailable(
        'Masuk dengan Google belum tersedia di versi web. '
        'Jalankan di emulator atau HP Android.',
      );
    }
    if (googleServerClientId.isEmpty) {
      throw const GoogleAuthUnavailable(
        'Masuk dengan Google belum dikonfigurasi. Jalankan dengan '
        '--dart-define=GOOGLE_SERVER_CLIENT_ID=<web client id>.',
      );
    }

    final signIn = GoogleSignIn.instance;
    if (!_initialized) {
      try {
        await signIn.initialize(serverClientId: googleServerClientId);
        _initialized = true;
      } catch (e) {
        debugPrint('[GoogleSignIn] initialize gagal: $e');
        throw GoogleAuthUnavailable(
          await _withAppIdentity('Masuk dengan Google gagal dimulai ($e).'),
        );
      }
    }

    try {
      final account = await signIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const GoogleAuthUnavailable(
          'Google tidak mengirim token. Periksa konfigurasi Client ID.',
        );
      }
      return idToken;
    } on GoogleSignInException catch (e) {
      final code = e.code.name;
      final detail = e.description == null ? code : '$code: ${e.description}';
      debugPrint('[GoogleSignIn] gagal ($detail) ${e.details ?? ''}');
      // Di Android, konfigurasi yang salah (SHA-1/package tidak cocok) sering
      // dilaporkan sebagai "canceled", jadi pesan tidak boleh disembunyikan.
      final reason = e.code == GoogleSignInExceptionCode.canceled
          ? 'Masuk dengan Google dibatalkan atau ditolak ($detail). Jika kamu '
                'tidak menutupnya sendiri, hampir pasti OAuth client Android '
                'belum cocok.'
          : 'Masuk dengan Google gagal ($detail).';
      throw GoogleAuthUnavailable(await _withAppIdentity(reason));
    } on GoogleAuthUnavailable {
      rethrow;
    } catch (e) {
      // Error platform lain (mis. PlatformException dari Credential Manager).
      debugPrint('[GoogleSignIn] gagal tak terduga: $e');
      throw GoogleAuthUnavailable(
        await _withAppIdentity('Masuk dengan Google gagal ($e).'),
      );
    }
  }
}
