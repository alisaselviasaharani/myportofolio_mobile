import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/snackbar.dart';
import 'package:provider/provider.dart';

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

const String superuserOnlyMessage =
    'Hanya superuser yang dapat menambah, mengedit, atau menghapus data.';

// sama seperti ensureLoggedIn tapi harus superuser
Future<bool> ensureSuperuser(BuildContext context) async {
  final loggedIn = await ensureLoggedIn(context);
  if (!loggedIn || !context.mounted) return false;
  if (context.read<AuthState>().isSuperuser) return true;
  showInfoSnackBar(context, superuserOnlyMessage);
  return false;
}
