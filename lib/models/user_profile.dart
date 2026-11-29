/// Data akun yang login, dari `GET /api/v1/auth/me/`.
class UserProfile {
  const UserProfile({
    required this.username,
    required this.email,
    required this.fullName,
    this.isSuperuser = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      isSuperuser: json['is_superuser'] == true,
    );
  }

  final String username;
  final String email;
  final String fullName;

  /// `true` jika akun superuser (pemilik portofolio): satu-satunya peran yang
  /// boleh menambah, mengedit, dan menghapus data di backend.
  final bool isSuperuser;

  /// Nama yang ditampilkan: nama lengkap, atau username jika kosong.
  String get displayName => fullName.isEmpty ? username : fullName;
}
