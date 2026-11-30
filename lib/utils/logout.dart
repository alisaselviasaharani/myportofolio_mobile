import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

// cabut token di server + hapus lokal, lalu ganti semua halaman ke Login
// stack diganti biar tidak bisa back ke halaman yang butuh login
Future<void> logoutAndShowLogin(
  BuildContext context, {
  String message = 'Berhasil logout.',
}) async {
  // ambil sebelum await, context bisa tidak berlaku lagi
  final auth = context.read<AuthState>();
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);

  await auth.logout();

  navigator.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen(entry: true)),
    (route) => false,
  );
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
