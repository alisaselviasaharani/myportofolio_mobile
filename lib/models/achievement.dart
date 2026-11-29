import 'package:json_annotation/json_annotation.dart';

part 'achievement.g.dart';

enum AchievementCategory {
  academic('Academic'),
  competition('Competition'),
  certification('Certification'),
  award('Award'),
  other('Other');

  const AchievementCategory(this.label);

  final String label;
}

/// Membaca `id` dari API sebagai teks (Django bisa mengirim UUID atau angka).
String? _idFromJson(Object? value) => value?.toString();

/// Membaca kategori dari teks API (tanpa membedakan huruf besar/kecil).
/// Nilai kosong atau tidak dikenal menjadi [AchievementCategory.other].
AchievementCategory _categoryFromJson(Object? value) {
  final text = value?.toString() ?? 'Other';
  return AchievementCategory.values.firstWhere(
    (item) => item.label.toLowerCase() == text.toLowerCase(),
    orElse: () => AchievementCategory.other,
  );
}

/// Kategori dikirim ke API sebagai label, misalnya `Academic`.
String _categoryToJson(AchievementCategory category) => category.label;

/// Data satu sertifikasi/penghargaan; cocok dengan `AchievementsSerializer`
/// di Django. `fromJson`/`toJson` dibuat oleh `json_serializable`
/// (`achievement.g.dart`, dihasilkan `build_runner` dan tidak di-commit).
@JsonSerializable(fieldRename: FieldRename.snake)
class Achievement {
  const Achievement({
    required this.title,
    required this.period,
    required this.description,
    required this.category,
    this.imageUrl = '',
    this.id,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) =>
      _$AchievementFromJson(json);

  /// Dibuat server, jadi tidak ikut dikirim saat POST/PATCH.
  @JsonKey(fromJson: _idFromJson, includeToJson: false)
  final String? id;

  @JsonKey(defaultValue: '')
  final String title;

  @JsonKey(defaultValue: '')
  final String period;

  @JsonKey(defaultValue: '')
  final String description;

  @JsonKey(fromJson: _categoryFromJson, toJson: _categoryToJson)
  final AchievementCategory category;

  @JsonKey(name: 'achievements_image_url', defaultValue: '')
  final String imageUrl;

  Map<String, dynamic> toJson() => _$AchievementToJson(this);
}
