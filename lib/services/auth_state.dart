import 'package:flutter/foundation.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

// token selalu di memori, disimpan lokal kalau 'Ingat saya'
class AuthState extends ChangeNotifier {
  AuthState(
    this._apiClient, {
    String? initialToken,
    bool initialIsSuperuser = false,
  }) : _token = initialToken,
       _isSuperuser = initialIsSuperuser;

  static const String _tokenKey = 'auth_token';

  final ApiClient _apiClient;
  String? _token;

  bool _isSuperuser;

  bool _stored = false;

  String? get token => _token;

  bool get isLoggedIn => _token != null;

  // cuma buat sembunyikan tombol, server tetap cek lewat DRF
  bool get isSuperuser => _token != null && _isSuperuser;

  // tamu tetap lihat tombol (diarahkan ke Login)
  bool get showWriteActions => !isLoggedIn || isSuperuser;

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_tokenKey);
      if (saved != null && saved.isNotEmpty) {
        _token = saved;
        _stored = true;
        await _loadRole();
        notifyListeners();
      }
    } catch (_) {
      // abaikan, tinggal login ulang
    }
  }

  Future<void> login(
    String username,
    String password, {
    bool remember = false,
  }) async {
    _token = await _apiClient.obtainToken(username, password);
    await _persist(remember);
    await _loadRole();
    notifyListeners();
  }

  Future<void> loginWithGoogle(String idToken, {bool remember = false}) async {
    _token = await _apiClient.loginWithGoogle(idToken);
    await _persist(remember);
    await _loadRole();
    notifyListeners();
  }

  Future<void> logout() async {
    final current = _token;
    if (current == null) return;
    try {
      await _apiClient.logout(token: current);
    } on ApiException {
      // token mungkin sudah kedaluwarsa, sesi lokal tetap dibersihkan
    } finally {
      _token = null;
      _isSuperuser = false;
      await _persist(false);
      notifyListeners();
    }
  }

  // gagal jaringan dianggap bukan superuser, 401 berarti sesi dihapus
  Future<void> _loadRole() async {
    final token = _token;
    if (token == null) return;
    try {
      final profile = await _apiClient.getProfile(token: token);
      _isSuperuser = profile.isSuperuser;
    } on ApiException catch (e) {
      _isSuperuser = false;
      if (e.statusCode == 401) {
        _token = null;
        await _persist(false);
      }
    } catch (_) {
      _isSuperuser = false;
    }
  }

  Future<void> _persist(bool remember) async {
    final shouldSave = remember && _token != null;
    if (!shouldSave && !_stored) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = _token;
      if (shouldSave && token != null) {
        await prefs.setString(_tokenKey, token);
        _stored = true;
      } else {
        await prefs.remove(_tokenKey);
        _stored = false;
      }
    } catch (_) {
      // abaikan, sesi tetap jalan di memori
    }
  }
}
