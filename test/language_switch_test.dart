import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/data/portfolio_store.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/about_page.dart';
import 'package:myportofolio_mobile/screens/skills_page.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/app_settings.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Widget _page(Widget home, AppSettings settings) {
  final apiClient = ApiClient();
  return MultiProvider(
    providers: [
      Provider.value(value: apiClient),
      ChangeNotifierProvider(create: (_) => AuthState(apiClient)),
      ChangeNotifierProvider.value(value: settings),
    ],
    child: MaterialApp(home: home),
  );
}

void main() {
  // PortfolioStore adalah singleton global; tanpa reset, data dari file tes
  // lain (urutan diacak) membuat hitungan "0 items" tidak menentu.
  setUp(() => PortfolioStore.instance.clear());

  group('Bahasa di halaman utama', () {
    testWidgets('Indonesia: kartu beranda berbahasa Indonesia', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(MyApp(apiClient: ApiClient()));

      expect(find.text('Tambah Pendidikan'), findsOneWidget);
      expect(find.text('Hai, aku Alisa! 👋'), findsOneWidget);
      expect(find.byTooltip('Beranda'), findsOneWidget);
    });

    testWidgets('English: kartu beranda dan navbar berganti', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(
        MyApp(apiClient: ApiClient(), initialLanguage: AppLanguage.en),
      );

      expect(find.text('Add Education'), findsOneWidget);
      expect(find.text('Tambah Pendidikan'), findsNothing);
      expect(find.text("Hi, I'm Alisa! 👋"), findsOneWidget);
      expect(find.text('0 items'), findsNWidgets(3));
      expect(find.byTooltip('Home'), findsOneWidget);
      expect(find.byTooltip('Beranda'), findsNothing);
    });

    testWidgets('Mengganti bahasa langsung mengubah halaman', (tester) async {
      _useTallScreen(tester);
      final settings = AppSettings();
      await tester.pumpWidget(_page(const SkillsPage(), settings));

      expect(find.text('Keahlianku'), findsOneWidget);
      expect(find.text('Kerja Sama Tim'), findsOneWidget);

      settings.setLanguage(AppLanguage.en);
      await tester.pump();

      expect(find.text('My Skills'), findsOneWidget);
      expect(find.text('Teamwork'), findsOneWidget);
      expect(find.text('Keahlianku'), findsNothing);
    });

    testWidgets('Halaman About ikut berganti bahasa', (tester) async {
      _useTallScreen(tester);
      final settings = AppSettings(AppLanguage.en);
      await tester.pumpWidget(_page(const AboutPage(), settings));

      expect(find.text('About Me'), findsOneWidget);
      expect(find.text('B.Sc. in Computer Science'), findsOneWidget);
    });
  });

  group('Bahasa tersimpan', () {
    test('tanpa pilihan tersimpan: Bahasa Indonesia', () async {
      SharedPreferences.setMockInitialValues({});

      expect(await AppSettings.loadSavedLanguage(), AppLanguage.id);
    });

    test('pilihan English yang tersimpan dibaca kembali', () async {
      SharedPreferences.setMockInitialValues({'app_language': 'en'});

      expect(await AppSettings.loadSavedLanguage(), AppLanguage.en);
    });

    test('setLanguage menyimpan pilihan', () async {
      SharedPreferences.setMockInitialValues({});

      AppSettings().setLanguage(AppLanguage.en);
      // Beri kesempatan penyimpanan asinkron selesai.
      await Future<void>.delayed(Duration.zero);

      expect(await AppSettings.loadSavedLanguage(), AppLanguage.en);
    });
  });
}
