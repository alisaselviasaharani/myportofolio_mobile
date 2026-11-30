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

  // cuma superuser yang boleh tambah/edit/hapus data
  final bool isSuperuser;

  String get displayName => fullName.isEmpty ? username : fullName;
}
