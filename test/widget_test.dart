import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/data/portfolio_store.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/achievement_form.dart';
import 'package:myportofolio_mobile/screens/contact_page.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/favorite_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/profile_screen.dart';
import 'package:myportofolio_mobile/screens/skills_page.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/app_settings.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/ocean_bottom_bar.dart';
import 'package:provider/provider.dart';

/// Kartu aksi di beranda beserta halaman tujuannya.
const List<(String, Type)> _cards = [
  ('Tambah Pendidikan', EducationFormPage),
  ('Pendidikanku', EducationListScreen),
  ('Tambah Pengalaman', ExperienceFormPage),
  ('Tambah Sertifikasi', AchievementFormPage),
  ('Keahlianku', SkillsPage),
  ('Hubungi Saya', ContactPage),
];

/// Halaman Add ... hanya untuk superuser: tamu diarahkan ke Login.
const Set<Type> _superuserPages = {
  EducationFormPage,
  ExperienceFormPage,
  AchievementFormPage,
};

/// Kartu yang langsung membuka halaman (kartu Add ... dites terpisah).
final List<(String, Type)> _openCards = _cards
    .where((card) => !_superuserPages.contains(card.$2))
    .toList();

/// Kartu Add ... beserta halaman form tujuannya.
final List<(String, Type)> _addCards = _cards
    .where((card) => _superuserPages.contains(card.$2))
    .toList();

/// Layar tinggi agar semua kartu dan tile drawer terlihat tanpa menggulir.
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Membuka drawer lewat tombol hamburger pada AppBar.
Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
}

/// Teks di dalam drawer (judul yang sama juga ada di kartu beranda).
Finder _inDrawer(String text) =>
    find.descendant(of: find.byType(Drawer), matching: find.text(text));

/// Membungkus [child] dengan provider yang dibutuhkan MyHomePage dan drawer.
Widget _withProviders(Widget child) {
  final apiClient = ApiClient();
  return MultiProvider(
    providers: [
      Provider.value(value: apiClient),
      ChangeNotifierProvider(create: (_) => AuthState(apiClient)),
      ChangeNotifierProvider(create: (_) => AppSettings()),
    ],
    child: child,
  );
}

void main() {
  setUp(() => PortfolioStore.instance.clear());

  testWidgets('Halaman utama menampilkan kartu aksi dan bagian portofolio', (
    WidgetTester tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(MyApp(apiClient: ApiClient()));

    // Judul AppBar dan label bagian "My Portfolio".
    expect(find.text('My Portfolio'), findsNWidgets(2));

    for (final (name, _) in _cards) {
      expect(find.text(name), findsOneWidget);
    }
    for (final title in ['Pendidikan', 'Pengalaman', 'Sertifikasi']) {
      expect(find.text(title), findsOneWidget);
    }
  });

  for (final (name, _) in _cards) {
    testWidgets('Kartu $name menampilkan SnackBar', (
      WidgetTester tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(MyApp(apiClient: ApiClient()));

      await tester.tap(find.text(name));
      await tester.pump();

      expect(find.text('Kamu telah menekan tombol $name!'), findsOneWidget);
    });
  }

  for (final (name, page) in _openCards) {
    testWidgets('Kartu $name membuka form dan bisa kembali', (
      WidgetTester tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(MyApp(apiClient: ApiClient()));

      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(find.byType(page), findsOneWidget);

      // Setara tombol kembali bawaan perangkat (Navigator.pop).
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.byType(page), findsNothing);
      expect(find.byType(MyHomePage), findsOneWidget);
    });
  }

  for (final (name, page) in _openCards) {
    testWidgets('Drawer membuka $name dan Home kembali ke utama', (
      WidgetTester tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(MyApp(apiClient: ApiClient()));

      await _openDrawer(tester);
      await tester.tap(_inDrawer(name));
      await tester.pumpAndSettle();
      expect(find.byType(page), findsOneWidget);

      // Drawer yang sama tersedia di halaman form.
      await _openDrawer(tester);
      await tester.tap(_inDrawer('Beranda'));
      await tester.pumpAndSettle();
      expect(find.byType(MyHomePage), findsOneWidget);
      expect(find.byType(page), findsNothing);
    });
  }

  for (final (name, page) in _addCards) {
    testWidgets('Kartu $name mengarah ke Login jika belum login', (
      WidgetTester tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(MyApp(apiClient: ApiClient()));

      await tester.tap(find.text(name));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(page), findsNothing);
    });

    testWidgets('Drawer $name mengarah ke Login jika belum login', (
      WidgetTester tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(MyApp(apiClient: ApiClient()));

      await _openDrawer(tester);
      await tester.tap(_inDrawer(name));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(page), findsNothing);
    });
  }

  testWidgets('Bagian My Portfolio menampilkan jumlah item dari store', (
    WidgetTester tester,
  ) async {
    _useTallScreen(tester);
    PortfolioStore.instance.addEducation(
      Education(
        institution: 'Universitas Indonesia',
        degree: 'S1 - Ilmu Komputer',
        startDate: DateTime(2023, 9, 1),
        endDate: DateTime(2027, 6, 1),
        period: '1 Sep 2023 - 1 Jun 2027',
      ),
    );
    await tester.pumpWidget(MyApp(apiClient: ApiClient()));

    expect(find.text('Pendidikan'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('0 item'), findsNWidgets(2));
  });

  testWidgets('Tile Education di My Portfolio membuka daftar pendidikan', (
    WidgetTester tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(MyApp(apiClient: ApiClient()));

    await tester.ensureVisible(find.text('Pendidikan'));
    await tester.tap(find.text('Pendidikan'));
    await tester.pumpAndSettle();

    expect(find.byType(EducationListScreen), findsOneWidget);
  });

  group('Halaman Skills dan Contact', () {
    testWidgets('Skills menampilkan tiga bagian kemampuan', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: SkillsPage()));

      for (final text in [
        'Keahlianku',
        'Keahlian Teknis',
        'Soft Skills',
        'Alat & Lainnya',
        'Python',
        'Java',
        'Git',
        'Kerja Sama Tim',
        'GitHub',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('Contact menolak form kosong dan email tidak valid', (
      tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: ContactPage()));

      await tester.ensureVisible(find.text('Kirim lewat Email'));
      await tester.tap(find.text('Kirim lewat Email'));
      await tester.pump();
      expect(find.text('Nama lengkap tidak boleh kosong!'), findsOneWidget);
      expect(find.text('Email tidak boleh kosong!'), findsOneWidget);
      expect(find.text('Pesan tidak boleh kosong!'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('contactEmailField')),
        'bukan-email',
      );
      await tester.pump();
      expect(find.text('Format email tidak valid!'), findsOneWidget);
    });

    Future<void> fillAndSend(WidgetTester tester) async {
      await tester.enterText(
        find.byKey(const Key('contactNameField')),
        'Alisa',
      );
      await tester.enterText(
        find.byKey(const Key('contactEmailField')),
        'alisa@ui.ac.id',
      );
      await tester.enterText(
        find.byKey(const Key('contactMessageField')),
        'Halo, apa kabar?',
      );
      await tester.ensureVisible(find.text('Kirim lewat Email'));
      await tester.tap(find.text('Kirim lewat Email'));
      await tester.pumpAndSettle();
    }

    testWidgets('Contact membuka aplikasi email dengan pesan terisi', (
      tester,
    ) async {
      _useTallScreen(tester);
      final launched = <Uri>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ContactPage(
            emailLauncher: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ),
      );

      await fillAndSend(tester);

      expect(launched, hasLength(1));
      final uri = launched.single;
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'alisaselvias@gmail.com');
      expect(uri.queryParameters['subject'], contains('Alisa'));
      expect(uri.queryParameters['body'], contains('Halo, apa kabar?'));
      expect(uri.queryParameters['body'], contains('alisa@ui.ac.id'));
      expect(find.textContaining('Aplikasi email dibuka'), findsOneWidget);
    });

    testWidgets('Contact tanpa aplikasi email: pesan disalin, isian tetap', (
      tester,
    ) async {
      _useTallScreen(tester);
      await tester.pumpWidget(
        MaterialApp(home: ContactPage(emailLauncher: (_) async => false)),
      );

      await fillAndSend(tester);

      expect(find.textContaining('Tidak ada aplikasi email'), findsOneWidget);
      expect(find.text('Halo, apa kabar?'), findsOneWidget);
    });
  });

  group('OceanBottomBar', () {
    Future<void> pumpBar(WidgetTester tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(
        _withProviders(
          const MaterialApp(
            home: Scaffold(
              body: SizedBox.expand(),
              bottomNavigationBar: OceanBottomBar(),
            ),
          ),
        ),
      );
    }

    testWidgets('Tombol tambah membuka lembar pilihan form', (
      WidgetTester tester,
    ) async {
      await pumpBar(tester);

      await tester.tap(find.byTooltip('Tambah'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah data'), findsOneWidget);

      // Tamu yang memilih Add ... diminta login lebih dulu.
      await tester.tap(find.text('Tambah Pendidikan'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(EducationFormPage), findsNothing);
    });

    testWidgets('Tombol Portofolio membuka daftar pendidikan', (
      WidgetTester tester,
    ) async {
      await pumpBar(tester);

      await tester.tap(find.byTooltip('Portofolio'));
      await tester.pumpAndSettle();
      expect(find.byType(EducationListScreen), findsOneWidget);
    });

    testWidgets('Tombol Favorit membuka halaman favorit', (
      WidgetTester tester,
    ) async {
      await pumpBar(tester);

      await tester.tap(find.byTooltip('Favorit'));
      await tester.pumpAndSettle();
      expect(find.byType(FavoriteScreen), findsOneWidget);
    });

    testWidgets('Tombol Profil membuka halaman profil', (
      WidgetTester tester,
    ) async {
      await pumpBar(tester);

      await tester.tap(find.byTooltip('Profil'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('Tombol Beranda membuka halaman utama', (
      WidgetTester tester,
    ) async {
      await pumpBar(tester);

      await tester.tap(find.byTooltip('Beranda'));
      await tester.pumpAndSettle();
      expect(find.byType(MyHomePage), findsOneWidget);
    });
  });
}
