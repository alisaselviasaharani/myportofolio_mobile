import 'package:flutter/foundation.dart';
import 'package:myportofolio_mobile/models/achievement.dart';
import 'package:myportofolio_mobile/models/education.dart';

// data portofolio disimpan di memori, hilang kalau app ditutup
// nanti diganti pakai REST API Django
class PortfolioStore {
  PortfolioStore._();

  static final PortfolioStore instance = PortfolioStore._();

  final ValueNotifier<List<Education>> educations = ValueNotifier(const []);
  final ValueNotifier<List<Achievement>> achievements = ValueNotifier(const []);

  final ValueNotifier<List<Education>> favorites = ValueNotifier(const []);

  // model Experience belum ada, simpan jumlahnya dulu
  final ValueNotifier<int> experienceCount = ValueNotifier(0);

  void addEducation(Education education) {
    educations.value = [...educations.value, education];
  }

  void updateEducation(Education old, Education updated) {
    // Status favorit ikut berpindah ke versi yang baru.
    final favIndex = favorites.value.indexOf(old);
    if (favIndex != -1) {
      final favs = [...favorites.value];
      favs[favIndex] = updated;
      favorites.value = favs;
    }
    final index = educations.value.indexOf(old);
    if (index == -1) {
      return;
    }
    final list = [...educations.value];
    list[index] = updated;
    educations.value = list;
  }

  void removeEducation(Education education) {
    bool same(Education e) =>
        identical(e, education) ||
        (education.id != null && e.id == education.id);
    educations.value = educations.value.where((e) => !same(e)).toList();
    favorites.value = favorites.value.where((e) => !same(e)).toList();
  }

  // ganti semua data dari Django, field lokal (deskripsi dll) dipertahankan
  // selama id sama dan periodenya tidak berubah
  void replaceEducations(List<Education> fetched) {
    final local = {
      for (final e in educations.value)
        if (e.id != null) e.id!: e,
    };
    final merged = [
      for (final server in fetched) _withLocalExtras(server, local[server.id]),
    ];
    final byId = {
      for (final e in merged)
        if (e.id != null) e.id!: e,
    };
    final favs = <Education>[];
    for (final fav in favorites.value) {
      if (fav.id == null) {
        favs.add(fav);
      } else if (byId[fav.id] != null) {
        favs.add(byId[fav.id]!);
      }
    }
    educations.value = merged;
    favorites.value = favs;
  }

  static Education _withLocalExtras(Education server, Education? local) {
    if (local == null || local.period != server.period) {
      return server;
    }
    return server.copyWith(
      isCurrent: local.isCurrent,
      description: local.description,
      courses: local.courses,
      startDate: local.startDate,
      endDate: local.endDate,
    );
  }

  bool isFavorite(Education education) => favorites.value.contains(education);

  void toggleFavorite(Education education) {
    favorites.value = isFavorite(education)
        ? favorites.value.where((e) => e != education).toList()
        : [...favorites.value, education];
  }

  void addAchievement(Achievement achievement) {
    achievements.value = [...achievements.value, achievement];
  }

  void addExperience() {
    experienceCount.value = experienceCount.value + 1;
  }

  void removeExperience() {
    if (experienceCount.value > 0) {
      experienceCount.value = experienceCount.value - 1;
    }
  }

  void removeAchievement(Achievement achievement) {
    achievements.value = achievements.value
        .where(
          (a) =>
              !(identical(a, achievement) ||
                  (achievement.id != null && a.id == achievement.id)),
        )
        .toList();
  }

  void clear() {
    educations.value = const [];
    favorites.value = const [];
    achievements.value = const [];
    experienceCount.value = 0;
  }
}
