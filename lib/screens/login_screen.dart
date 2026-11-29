import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/l10n/app_strings.dart';
import 'package:myportofolio_mobile/screens/forgot_password_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/register_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/services/google_auth.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';
import 'package:myportofolio_mobile/utils/auth_errors.dart';
import 'package:myportofolio_mobile/utils/notify.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/auth_form_parts.dart';
import 'package:myportofolio_mobile/widgets/auth_scaffold.dart';
import 'package:myportofolio_mobile/widgets/mascots.dart';
import 'package:provider/provider.dart';

/// Halaman login: menukar username + password Django menjadi token DRF.
///
/// Mengembalikan `true` lewat `Navigator.pop(context, true)` jika berhasil,
/// sehingga bisa dipakai oleh `ensureLoggedIn`. Jika [entry] `true` (pintu
/// masuk aplikasi), berhasil login atau memilih tamu membuka beranda dan
/// mengganti seluruh stack. Dari sini pengguna juga bisa membuka
/// [RegisterScreen] dan [ForgotPasswordScreen], atau masuk dengan Google.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.entry = false,
    this.googleIdTokenProvider,
  });

  /// `true` jika halaman ini pintu masuk aplikasi (bukan dibuka dari halaman
  /// lain yang menunggu hasil login).
  final bool entry;

  /// Pengambil ID token Google. Bawaannya [GoogleAuthService.getIdToken];
  /// bisa diganti palsu pada test.
  final GoogleIdTokenProvider? googleIdTokenProvider;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _remember = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final auth = context.read<AuthState>();
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Backend hanya memeriksa field `username` (tidak menerima email).
      await auth.login(
        _identifier.text.trim(),
        _password.text,
        remember: _remember,
      );
      if (!mounted) return;
      _finish();
    } catch (e) {
      if (!mounted) return;
      showInfoSnackBar(
        context,
        authErrorMessage(
          e,
          failed: 'Login gagal',
          rejected: _identifier.text.contains('@')
              ? 'Login memakai username, bukan email. Isi username akunmu '
                    'dan kata sandi.'
              : 'Username atau kata sandi salah.',
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  /// Login berhasil: dari pintu masuk membuka beranda, selain itu kembali
  /// ke halaman pemanggil dengan hasil `true`.
  void _finish() {
    // Notifikasi (di layar Notifikasi) bahwa login berhasil, baik lewat
    // username/kata sandi maupun Google.
    final strings = AppStrings.of(context, listen: false);
    pushNotification(
      context,
      strings.get('loginNotifTitle'),
      strings.get('loginNotifBody'),
    );
    if (widget.entry) {
      _openHome();
    } else {
      Navigator.pop(context, true);
    }
  }

  void _openHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => MyHomePage()),
      (route) => false,
    );
  }

  /// Masuk dengan Google: ambil ID token lalu tukar ke token DRF. Dibatalkan
  /// pengguna (token `null`) bukan error.
  Future<void> _loginWithGoogle() async {
    if (_isSubmitting) return;

    final provider =
        widget.googleIdTokenProvider ?? GoogleAuthService.getIdToken;
    final auth = context.read<AuthState>();
    setState(() {
      _isSubmitting = true;
    });

    try {
      final idToken = await provider();
      if (idToken == null) return;
      await auth.loginWithGoogle(idToken, remember: _remember);
      if (!mounted) return;
      _finish();
    } on GoogleAuthUnavailable catch (e) {
      if (!mounted) return;
      showInfoSnackBar(
        context,
        e.message,
        duration: const Duration(seconds: 20),
      );
    } catch (e) {
      if (!mounted) return;
      showInfoSnackBar(
        context,
        _googleServerMessage(e),
        duration: const Duration(seconds: 12),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  /// Pesan untuk kegagalan saat menukar ID token Google di server. Pesan asli
  /// dari server ditampilkan (mis. "Login Google belum dikonfigurasi di
  /// server") supaya penyebabnya bisa dibedakan dari "token tidak valid".
  String _googleServerMessage(Object error) {
    final fallback = authErrorMessage(
      error,
      failed: 'Masuk dengan Google gagal',
      rejected: 'Akun Google tidak dapat diverifikasi.',
    );
    if (error is! ApiException) return fallback;
    final detail = apiErrorDetail(error);
    if (detail == null) return fallback;
    final hint = detail.toLowerCase().contains('belum dikonfigurasi')
        ? '\nIsi GOOGLE_CLIENT_IDS di environment server lalu deploy ulang.'
        : '';
    return 'Masuk dengan Google gagal (status ${error.statusCode}): '
        '$detail$hint';
  }

  void _continueAsGuest() {
    if (widget.entry) {
      _openHome();
    } else {
      Navigator.pop(context, false);
    }
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      formKey: _formKey,
      title: 'Login',
      subtitle: 'Selamat datang kembali!\nMasuk ke akun portfoliomu.',
      mascot: const JellyfishMascot(width: 96),
      children: [
        AuthTextField(
          key: const Key('usernameField'),
          controller: _identifier,
          hint: 'Username',
          icon: Icons.person_outline,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.username],
          validator: (value) =>
              FormValidators.requiredText(value, fieldName: 'Username'),
        ),
        const SizedBox(height: 14),
        AuthTextField(
          key: const Key('passwordField'),
          controller: _password,
          hint: 'Kata Sandi',
          icon: Icons.lock_outline,
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _submit(),
          validator: (value) => (value == null || value.isEmpty)
              ? 'Kata sandi tidak boleh kosong!'
              : null,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _remember = !_remember),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      key: const Key('rememberCheckbox'),
                      value: _remember,
                      onChanged: (value) =>
                          setState(() => _remember = value ?? false),
                      activeColor: AuthColors.purpleEnd,
                      side: const BorderSide(color: OceanColors.navy, width: 2),
                      visualDensity: VisualDensity.compact,
                    ),
                    const Flexible(
                      child: Text(
                        'Ingat saya',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: OceanColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AuthLink(
              label: 'Lupa Kata Sandi?',
              underline: true,
              onTap: () => _open(const ForgotPasswordScreen()),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AuthButton(label: 'Masuk', loading: _isSubmitting, onPressed: _submit),
        const SizedBox(height: 24),
        const AuthDivider(label: 'atau masuk dengan'),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SocialCircleButton(
              tooltip: 'Masuk dengan Google',
              onTap: _loginWithGoogle,
              child: const Text(
                'G',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF4285F4),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AuthPrompt(
          question: 'Belum punya akun?',
          action: 'Daftar',
          onTap: () => _open(const RegisterScreen()),
        ),
        const SizedBox(height: 4),
        Center(
          child: AuthLink(
            key: const Key('guestLink'),
            label: 'Lanjut sebagai tamu',
            underline: true,
            onTap: _continueAsGuest,
          ),
        ),
      ],
    );
  }
}
