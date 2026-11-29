import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/about_page.dart';
import 'package:myportofolio_mobile/screens/skills_page.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/app_settings.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home) {
  final apiClient = ApiClient();
  return MultiProvider(
    providers: [
      Provider.value(value: apiClient),
      ChangeNotifierProvider(create: (_) => AuthState(apiClient)),
      ChangeNotifierProvider(create: (_) => AppSettings()),
    ],
    child: MaterialApp(home: home),
  );
}

void main() {
  group('AboutPage', () {
    testWidgets('menampilkan profil, data singkat, dan navbar bawah', (
      tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(_app(const AboutPage()));

      expect(find.text('Tentang Saya'), findsOneWidget);
      expect(find.text('Alisa Selvia Saharani'), findsOneWidget);
      expect(find.text('2506618433'), findsOneWidget);
      expect(find.text('S1 Ilmu Komputer'), findsOneWidget);
      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('LinkedIn'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.byTooltip('Beranda'), findsOneWidget);
    });

    testWidgets('tombol sosial membuka tautan yang benar', (tester) async {
      _useTallScreen(tester);
      final launched = <Uri>[];
      await tester.pumpWidget(
        _app(
          AboutPage(
            linkLauncher: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('aboutGithub')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('aboutEmail')));
      await tester.pump();

      expect(launched.map((uri) => uri.toString()), [
        'https://github.com/alisaselviasaharani',
        'mailto:alisa.selvia@ui.ac.id',
      ]);
    });

    testWidgets('tautan gagal dibuka: tampil info, halaman tetap', (
      tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(
        _app(AboutPage(linkLauncher: (_) async => false)),
      );

      await tester.tap(find.byKey(const Key('aboutLinkedin')));
      await tester.pump();

      expect(find.textContaining('LinkedIn tidak bisa dibuka'), findsOneWidget);
      expect(find.byType(AboutPage), findsOneWidget);
    });

    testWidgets('jalan pintas Skills membuka halaman Skills', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(_app(const AboutPage()));

      await tester.ensureVisible(find.byKey(const Key('aboutSkills')));
      await tester.tap(find.byKey(const Key('aboutSkills')));
      await tester.pumpAndSettle();

      expect(find.byType(SkillsPage), findsOneWidget);
    });

    testWidgets('menu About di drawer membuka halaman About', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(_app(const SkillsPage()));

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('Tentang Saya'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AboutPage), findsOneWidget);
    });
  });
}
