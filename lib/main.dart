import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/splash_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/app_settings.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/services/notification_state.dart';
import 'package:myportofolio_mobile/theme/ocean_theme.dart';

import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bahasa yang dipilih terakhir kali dipakai lagi saat aplikasi dibuka.
  final language = await AppSettings.loadSavedLanguage();

  runApp(
    MyApp(apiClient: ApiClient(), showIntro: true, initialLanguage: language),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    required this.apiClient,
    this.showIntro = false,
    this.initialLanguage = AppLanguage.id,
    super.key,
  });

  final ApiClient apiClient;

  // true: splash, onboarding, lalu login. false: langsung ke beranda
  final bool showIntro;

  final AppLanguage initialLanguage;

  ThemeMode _getThemeMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return ThemeMode.system;

      case AppThemeMode.light:
        return ThemeMode.light;

      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: apiClient),

        ChangeNotifierProvider(create: (_) => AuthState(apiClient)),

        ChangeNotifierProvider(create: (_) => AppSettings(initialLanguage)),

        ChangeNotifierProvider(
          create: (context) => NotificationState(context.read<AppSettings>()),
        ),
      ],

      child: Consumer<AppSettings>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'MyPortfolio',

            theme: buildOceanTheme(),

            // dark theme masih bawaan, nanti bisa diganti
            darkTheme: ThemeData.dark(),

            themeMode: _getThemeMode(settings.themeMode),

            // batasi lebar di web/desktop
            builder: (context, child) {
              return ColoredBox(
                color: const Color(0xFFCDEEF9),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: child,
                  ),
                ),
              );
            },

            home: showIntro ? const SplashScreen() : MyHomePage(),
          );
        },
      ),
    );
  }
}
