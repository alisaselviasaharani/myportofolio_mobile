/// Base URL backend Django REST Framework.
///
/// Bawaannya server PWS tempat website portofolio dan semua akun berada, jadi
/// HP asli bisa langsung login. Untuk backend lokal, timpa lewat
/// `--dart-define=API_BASE_URL=http://10.0.2.2:8000` (emulator Android) atau
/// `http://localhost:8000` setelah `adb reverse tcp:8000 tcp:8000` (HP lewat USB).
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://alisa-selvia-myportofolio.pws.cs.ui.ac.id',
);

/// Versi aplikasi yang ditampilkan di Pengaturan > Tentang Aplikasi.
const String appVersion = '2.0.0';

const String googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: '492898133732-ablinjnv58q1r9stjgoaj3jhld5d87i9.apps.googleusercontent.com',
);

/// Package name Android; harus sama dengan OAuth client Android di Google Cloud.
const String androidPackageName = 'com.example.myportofolio_mobile';

const bool stillStudyingAtUI = true;

/// Alamat email tujuan tombol "Kirim lewat Email" di halaman Contact.
const String contactRecipientEmail = 'alisa.selvia@gmail.com';
