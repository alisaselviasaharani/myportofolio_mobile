import 'package:json_annotation/json_annotation.dart';
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/utils/institution_assets.dart';
import 'package:myportofolio_mobile/utils/period_format.dart';

part 'education.g.dart';

/// Membaca `id` dari API sebagai teks (Django memakai angka untuk Education).
String? _idFromJson(Object? value) => value?.toString();

/// Jenjang pendidikan yang bisa dipilih pada form.
enum DegreeLevel {
  junior('SMP', 'SMP'),
  highSchool('SMA', 'SMA/SMK'),
  diploma('D3', 'D3 (Diploma)'),
  bachelor('S1', 'S1 (Sarjana)'),
  master('S2', 'S2 (Magister)'),
  doctor('S3', 'S3 (Doktor)');

  const DegreeLevel(this.label, this.fullLabel);

  /// Singkatan yang dipakai di daftar, misalnya `S1`.
  final String label;

  /// Teks lengkap untuk dropdown dan halaman detail, misalnya `S1 (Sarjana)`.
  final String fullLabel;

  /// Mencari jenjang dari singkatan, misalnya `S1`. Mengenali `MTS` sebagai SMP.
  /// Mengembalikan `null` jika tidak dikenali.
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

/// Data satu riwayat pendidikan.
///
/// Field `id`, `institution`, `degree`, `period`, `logo`, dan `website`
/// mengikuti model Django `Education` (REST API). Field lain (`level`,
/// `major`, `isCurrent`, `description`, `courses`, `startDate`, `endDate`)
/// dipakai tampilan daftar, detail, dan form.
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

  /// Dibuat server, jadi tidak ikut dikirim saat POST/PATCH.
  @JsonKey(fromJson: _idFromJson, includeToJson: false)
  final String? id;

  /// Nama institusi (maks. 100 karakter pada model).
  @JsonKey(defaultValue: '')
  final String institution;

  /// Jenjang dan jurusan, misalnya `S1 - Ilmu Komputer` (maks. 100 karakter).
  @JsonKey(defaultValue: '')
  final String degree;

  /// Periode dalam bentuk teks (maks. 50 karakter pada model).
  @JsonKey(defaultValue: '')
  final String period;

  /// Tanggal mulai. Kosong untuk data dari API yang hanya punya teks periode.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? startDate;

  /// Tanggal selesai (atau perkiraan lulus). Kosong jika belum ditentukan.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? endDate;

  @JsonKey(defaultValue: '')
  final String logo;

  /// URL website institusi (opsional, maks. 255 karakter pada model).
  @JsonKey(defaultValue: '')
  final String website;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final DegreeLevel level;

  /// Program studi / jurusan.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String major;

  /// `true` jika masih berstatus mahasiswa/siswa (status "Aktif").
  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isCurrent;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String description;

  /// Mata kuliah relevan.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final List<String> courses;

  /// Status yang ditampilkan: `Aktif` atau `Lulus`.
  String get statusLabel => isCurrent ? 'Aktif' : 'Lulus';

  /// Teks jenjang dan program studi, misalnya `S1 – Ilmu Komputer`.
  /// Jika program studi kosong, dipakai [degree].
  String get subtitle => major.isEmpty ? degree : '${level.label} – $major';

  /// Membaca data dari Django. Field yang ada di API (`id`, `institution`,
  /// `degree`, `period`, `logo`, `website`) diisi oleh kode hasil generate;
  /// `level`, `major`, dan `isCurrent` diturunkan dari `degree` dan `period`
  /// karena Django tidak menyimpannya.
  factory Education.fromJson(Map<String, dynamic> json) {
    final base = _$EducationFromJson(json);
    final degree = base.degree;
    // Format degree dari form: "S1 - Ilmu Komputer".
    final separator = degree.indexOf(' - ');
    final level = separator == -1
        ? DegreeLevel.fromLabel(degree)
        : DegreeLevel.fromLabel(degree.substring(0, separator));
    final major = separator == -1 ? '' : degree.substring(separator + 3);
    return base.copyWith(
      level: level ?? DegreeLevel.bachelor,
      major: major,
      // Django tidak menyimpan status. Masih aktif jika periode berakhir
      // "Sekarang" atau tanggal akhirnya (perkiraan lulus) belum lewat.
      isCurrent:
          isPeriodOngoing(base.period) ||
          (stillStudyingAtUI &&
              isUniversitasIndonesia(base.institution) &&
              (level ?? DegreeLevel.bachelor) == DegreeLevel.bachelor),
    );
  }

  /// Salinan dengan sebagian field diganti.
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

  /// Hanya field milik API yang dikirim; field tampilan tidak ikut.
  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
