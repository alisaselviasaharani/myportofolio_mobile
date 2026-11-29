import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/achievement.dart';
import 'package:myportofolio_mobile/models/education.dart';

void main() {
  group('Achievement (json_serializable)', () {
    test('fromJson memetakan field API dan kategori tanpa beda huruf', () {
      final a = Achievement.fromJson(const {
        'id': '7c1e0000-0000-0000-0000-000000000001',
        'title': 'Juara 1',
        'period': '2025',
        'description': 'Lomba nasional',
        'category': 'competition',
        'achievements_image_url': 'https://contoh.com/a.png',
      });
      expect(a.id, '7c1e0000-0000-0000-0000-000000000001');
      expect(a.title, 'Juara 1');
      expect(a.category, AchievementCategory.competition);
      expect(a.imageUrl, 'https://contoh.com/a.png');
    });

    test('nilai null atau kategori asing memakai nilai bawaan', () {
      final a = Achievement.fromJson(const {
        'title': 'Tanpa data',
        'period': null,
        'description': null,
        'category': 'tidak-dikenal',
        'achievements_image_url': null,
      });
      expect(a.id, isNull);
      expect(a.period, '');
      expect(a.description, '');
      expect(a.imageUrl, '');
      expect(a.category, AchievementCategory.other);
    });

    test('toJson memakai label kategori dan tidak menyertakan id', () {
      const a = Achievement(
        id: 'x',
        title: 'Juara 1',
        period: '2025',
        description: 'Lomba',
        category: AchievementCategory.academic,
        imageUrl: 'https://contoh.com/a.png',
      );
      expect(a.toJson(), {
        'title': 'Juara 1',
        'period': '2025',
        'description': 'Lomba',
        'category': 'Academic',
        'achievements_image_url': 'https://contoh.com/a.png',
      });
    });
  });

  group('Education (json_serializable)', () {
    test('fromJson membaca id angka dan menurunkan jenjang dan jurusan', () {
      final e = Education.fromJson(const {
        'id': 3,
        'institution': 'SMAN 65 Jakarta',
        'degree': 'SMA - IPA',
        'period': '2022 - 2025',
        'logo': null,
        'website': null,
      });
      expect(e.id, '3');
      expect(e.institution, 'SMAN 65 Jakarta');
      expect(e.level, DegreeLevel.highSchool);
      expect(e.major, 'IPA');
      expect(e.logo, '');
      expect(e.website, '');
    });

    test('toJson hanya mengirim field milik API', () {
      final e = Education(
        id: '3',
        institution: 'Universitas Indonesia',
        degree: 'S1 - Ilmu Komputer',
        period: 'Sep 2023 – Jun 2027',
        logo: '/static/img/logoUI.png',
        website: 'https://www.ui.ac.id/',
        major: 'Ilmu Komputer',
        description: 'Tidak dikirim',
        courses: const ['PBP'],
        startDate: DateTime(2023, 9),
      );
      expect(e.toJson(), {
        'institution': 'Universitas Indonesia',
        'degree': 'S1 - Ilmu Komputer',
        'period': 'Sep 2023 – Jun 2027',
        'logo': '/static/img/logoUI.png',
        'website': 'https://www.ui.ac.id/',
      });
    });
  });
}
