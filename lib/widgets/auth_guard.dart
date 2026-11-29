import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:provider/provider.dart';

/// Ensures the user is authenticated, pushing [LoginScreen] when needed.
///
/// Mengembalikan `true` jika pengguna sudah/berhasil login.
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) {
    return true;
  }
  final loggedIn = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),
  );
  return loggedIn ?? false;
}

/// Pesan saat akun biasa mencoba menambah, mengedit, atau menghapus data.
const String superuserOnlyMessage =
    'Hanya superuser yang dapat menambah, mengedit, atau menghapus data.';

/// Seperti [ensureLoggedIn], tetapi akunnya juga harus superuser.
///
/// Dipakai oleh semua aksi tulis (tambah, edit, hapus). Jika login berhasil
/// namun akunnya bukan superuser, tampil SnackBar dan hasilnya `false`.
Future<bool> ensureSuperuser(BuildContext context) async {
  final loggedIn = await ensureLoggedIn(context);
  if (!loggedIn || !context.mounted) return false;
  if (context.read<AuthState>().isSuperuser) return true;
  showInfoSnackBar(context, superuserOnlyMessage);
  return false;
}
