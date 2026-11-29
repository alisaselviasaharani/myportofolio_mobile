import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/data/portfolio_store.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/profile_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Future<void> _pumpProfile(
  WidgetTester tester, {
  ApiClient? client,
  String? token,
}) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final apiClient = client ?? ApiClient();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider.value(value: apiClient),
        ChangeNotifierProvider(
          create: (_) => AuthState(apiClient, initialToken: token),
        ),
      ],
      child: const MaterialApp(home: ProfileScreen()),
    ),
  );
}

void main() {
  setUp(() => PortfolioStore.instance.clear());

  testWidgets('Belum login: meminta login, bukan identitas pemilik', (
    tester,
  ) async {
    await _pumpProfile(tester);

    expect(find.text('Belum login'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Alisa Selvia Saharani'), findsNothing);
  });

  testWidgets('Sudah login: menampilkan profil akun dari /auth/me/', (
    tester,
  ) async {
    final client = ApiClient(
      baseUrl: 'http://test',
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/me/');
        expect(request.headers['Authorization'], 'Token abc123');
        return http.Response(
          jsonEncode({
            'username': 'budi',
            'email': 'budi@example.com',
            'full_name': 'Budi Santoso',
          }),
          200,
        );
      }),
    );
    await _pumpProfile(tester, client: client, token: 'abc123');
    await tester.pumpAndSettle();

    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('@budi'), findsOneWidget);
    expect(find.text('budi@example.com'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('Gagal memuat profil menampilkan tombol Retry', (tester) async {
    final client = ApiClient(
      baseUrl: 'http://test',
      client: MockClient((request) async => http.Response('error', 500)),
    );
    await _pumpProfile(tester, client: client, token: 'abc123');
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat profil.'), findsOneWidget);
    expect(find.byKey(const Key('retryProfileButton')), findsOneWidget);
  });

  testWidgets('Ringkasan jumlah mengikuti store', (tester) async {
    final education = Education(
      institution: 'Universitas Indonesia',
      degree: 'S1 - Ilmu Komputer',
      startDate: DateTime(2023, 9, 1),
      period: 'Sep 2023',
    );
    PortfolioStore.instance
      ..addEducation(education)
      ..toggleFavorite(education);
    await _pumpProfile(tester);

    // Education dan Favorit bernilai 1; Experience dan Certifications 0.
    expect(find.text('1'), findsNWidgets(2));
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('Favorit'), findsWidgets);
  });
}
