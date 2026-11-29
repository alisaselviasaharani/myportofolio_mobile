import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/data/portfolio_store.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/user_profile.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

const _experience = Experience(
  id: 'e1',
  position: 'Backend Intern',
  company: 'PT Contoh',
  description: 'Membuat REST API.',
  type: 'Internship',
);

/// Menampilkan [child] dengan AuthState yang diatur lewat [token] dan
/// [superuser]; semua permintaan HTTP dijawab [handler].
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  String? token,
  bool superuser = false,
  MockClientHandler? handler,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final client = ApiClient(
    baseUrl: 'http://test',
    client: MockClient(handler ?? (request) async => http.Response('[]', 200)),
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider.value(value: client),
        ChangeNotifierProvider(
          create: (_) => AuthState(
            client,
            initialToken: token,
            initialIsSuperuser: superuser,
          ),
        ),
      ],
      child: MaterialApp(home: child),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => PortfolioStore.instance.clear());

  test('UserProfile membaca is_superuser (bawaan false)', () {
    final owner = UserProfile.fromJson(const {
      'username': 'owner',
      'email': 'owner@example.com',
      'full_name': 'Alisa Selvia',
      'is_superuser': true,
    });
    final regular = UserProfile.fromJson(const {
      'username': 'budi',
      'email': 'budi@example.com',
      'full_name': 'Budi',
    });
    expect(owner.isSuperuser, isTrue);
    expect(regular.isSuperuser, isFalse);
  });

  group('Daftar', () {
    testWidgets('superuser melihat tombol Tambah', (tester) async {
      await _pump(
        tester,
        const ExperienceListScreen(),
        token: 'tok',
        superuser: true,
      );
      expect(find.byKey(const Key('addExperienceButton')), findsOneWidget);
    });

    testWidgets('akun login biasa tidak melihat tombol Tambah', (tester) async {
      await _pump(tester, const ExperienceListScreen(), token: 'tok');
      expect(find.byKey(const Key('addExperienceButton')), findsNothing);
    });

    testWidgets('tamu melihat tombol Tambah dan diarahkan ke Login', (
      tester,
    ) async {
      await _pump(tester, const ExperienceListScreen());
      expect(find.byKey(const Key('addExperienceButton')), findsOneWidget);

      await tester.tap(find.byKey(const Key('addExperienceButton')));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(ExperienceFormPage), findsNothing);
    });
  });

  group('Detail', () {
    testWidgets('superuser melihat tombol edit dan hapus', (tester) async {
      await _pump(
        tester,
        const ExperienceDetailScreen(experience: _experience),
        token: 'tok',
        superuser: true,
      );
      expect(find.byKey(const Key('editButton')), findsOneWidget);
      expect(find.byKey(const Key('deleteButton')), findsOneWidget);
    });

    testWidgets('akun login biasa tidak melihat edit dan hapus', (
      tester,
    ) async {
      await _pump(
        tester,
        const ExperienceDetailScreen(experience: _experience),
        token: 'tok',
      );
      expect(find.byKey(const Key('editButton')), findsNothing);
      expect(find.byKey(const Key('deleteButton')), findsNothing);
      // Aksi baca-saja (bagikan) tetap ada.
      expect(find.byTooltip('Bagikan'), findsOneWidget);
    });
  });

  group('ensureSuperuser', () {
    Future<void> pumpGuard(
      WidgetTester tester, {
      required bool superuser,
      required List<bool> results,
    }) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  results.add(await ensureSuperuser(context));
                },
                child: const Text('aksi tulis'),
              ),
            ),
          ),
        ),
        token: 'tok',
        superuser: superuser,
        handler: (request) async => http.Response(jsonEncode({}), 200),
      );
    }

    testWidgets('superuser lolos', (tester) async {
      final results = <bool>[];
      await pumpGuard(tester, superuser: true, results: results);

      await tester.tap(find.text('aksi tulis'));
      await tester.pumpAndSettle();

      expect(results, [true]);
      expect(find.text(superuserOnlyMessage), findsNothing);
    });

    testWidgets('akun biasa ditolak dengan SnackBar', (tester) async {
      final results = <bool>[];
      await pumpGuard(tester, superuser: false, results: results);

      await tester.tap(find.text('aksi tulis'));
      await tester.pump();

      expect(results, [false]);
      expect(find.text(superuserOnlyMessage), findsOneWidget);
    });
  });
}
