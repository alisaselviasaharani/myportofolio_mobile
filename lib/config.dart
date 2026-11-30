// base URL backend Django, default ke server PWS (HP asli bisa langsung login)
// backend lokal: timpa lewat --dart-define=API_BASE_URL=...
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://alisa-selvia-myportofolio.pws.cs.ui.ac.id',
);

const String appVersion = '2.0.0';

const String googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: '492898133732-ablinjnv58q1r9stjgoaj3jhld5d87i9.apps.googleusercontent.com',
);

// harus sama dengan OAuth client Android di Google Cloud
const String androidPackageName = 'com.example.myportofolio_mobile';

const bool stillStudyingAtUI = true;

const String contactRecipientEmail = 'alisaselvias@gmail.com';
