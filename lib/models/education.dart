import 'package:json_annotation/json_annotation.dart';
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/utils/institution_assets.dart';
import 'package:myportofolio_mobile/utils/period_format.dart';

part 'education.g.dart';

String? _idFromJson(Object? value) => value?.toString();

enum DegreeLevel {
  junior('SMP', 'SMP'),
  highSchool('SMA', 'SMA/SMK'),
  diploma('D3', 'D3 (Diploma)'),
  bachelor('S1', 'S1 (Sarjana)'),
  master('S2', 'S2 (Magister)'),
  doctor('S3', 'S3 (Doktor)');

  const DegreeLevel(this.label, this.fullLabel);

  final String label;

  final String fullLabel;

  // 'MTS' dianggap SMP, null kalau tidak dikenali
  static DegreeLevel? fromLabel(String text) {
    final upper = text.trim().toUpperCase();
    if (upper == 'MTS') {
      return DegreeLevel.junior;
    }
    for (final level in DegreeLevel.values) {
      if (level.label == upper) {
        return level;
      }
    }
    return null;
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.institution,
    required this.degree,
    required this.period,
    this.startDate,
    this.endDate,
    this.logo = '',
    this.website = '',
    this.level = DegreeLevel.bachelor,
    this.major = '',
    this.isCurrent = false,
    this.description = '',
    this.courses = const [],
  });

  // dibuat server, tidak ikut dikirim saat POST/PATCH
  @JsonKey(fromJson: _idFromJson, includeToJson: false)
  final String? id;

  @JsonKey(defaultValue: '')
  final String institution;

  @JsonKey(defaultValue: '')
  final String degree;

  @JsonKey(defaultValue: '')
  final String period;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? startDate;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? endDate;

  @JsonKey(defaultValue: '')
  final String logo;

  @JsonKey(defaultValue: '')
  final String website;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final DegreeLevel level;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String major;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isCurrent;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String description;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final List<String> courses;

  String get statusLabel => isCurrent ? 'Aktif' : 'Lulus';

  String get subtitle => major.isEmpty ? degree : '${level.label} – $major';

  // level, major, isCurrent diturunkan dari degree dan period
  factory Education.fromJson(Map<String, dynamic> json) {
    final base = _$EducationFromJson(json);
    final degree = base.degree;
    // format degree dari form: S1 - Ilmu Komputer
    final separator = degree.indexOf(' - ');
    final level = separator == -1
        ? DegreeLevel.fromLabel(degree)
        : DegreeLevel.fromLabel(degree.substring(0, separator));
    final major = separator == -1 ? '' : degree.substring(separator + 3);
    return base.copyWith(
      level: level ?? DegreeLevel.bachelor,
      major: major,
      // Django tidak simpan status: aktif kalau periode 'Sekarang'
      // atau perkiraan lulus belum lewat
      isCurrent:
          isPeriodOngoing(base.period) ||
          (stillStudyingAtUI &&
              isUniversitasIndonesia(base.institution) &&
              (level ?? DegreeLevel.bachelor) == DegreeLevel.bachelor),
    );
  }

  Education copyWith({
    String? id,
    String? institution,
    String? degree,
    String? period,
    DateTime? startDate,
    DateTime? endDate,
    String? logo,
    String? website,
    DegreeLevel? level,
    String? major,
    bool? isCurrent,
    String? description,
    List<String>? courses,
  }) {
    return Education(
      id: id ?? this.id,
      institution: institution ?? this.institution,
      degree: degree ?? this.degree,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      logo: logo ?? this.logo,
      website: website ?? this.website,
      level: level ?? this.level,
      major: major ?? this.major,
      isCurrent: isCurrent ?? this.isCurrent,
      description: description ?? this.description,
      courses: courses ?? this.courses,
    );
  }

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
