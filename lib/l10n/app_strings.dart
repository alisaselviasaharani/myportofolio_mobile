import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/services/app_settings.dart';
import 'package:provider/provider.dart';

/// Teks dua bahasa (Indonesia / Inggris) untuk aplikasi.
class AppStrings {
  const AppStrings._(this._values);

  final Map<String, String> _values;

  /// Mengambil teks sesuai bahasa aktif.
  ///
  /// listen = true:
  /// Widget akan dibangun ulang saat bahasa berubah.
  ///
  /// listen = false:
  /// Mengambil bahasa tanpa berlangganan perubahan.
  static AppStrings of(BuildContext context, {bool listen = true}) {
    // Tanpa provider (mis. halaman dites sendiri) dipakai bahasa Indonesia.
    AppSettings? settings;
    try {
      settings = Provider.of<AppSettings>(context, listen: listen);
    } on ProviderNotFoundException {
      settings = null;
    }

    return forLanguage(settings?.language ?? AppLanguage.id);
  }

  /// Mengambil teks berdasarkan bahasa.
  static AppStrings forLanguage(AppLanguage language) {
    return language == AppLanguage.id ? _id : _en;
  }

  String get(String key) => _values[key] ?? key;

  String get settings => get('settings');
  String get accountProfile => get('accountProfile');
  String get language => get('language');
  String get notifications => get('notifications');
  String get appearance => get('appearance');
  String get light => get('light');
  String get dark => get('dark');
  String get system => get('system');
  String get about => get('about');
  String get version => get('version');
  String get logout => get('logout');
  String get indonesian => get('indonesian');
  String get english => get('english');

  String get navHome => get('navHome');
  String get navPortfolio => get('navPortfolio');
  String get navFavorite => get('navFavorite');
  String get navProfile => get('navProfile');
  String get navAdd => get('navAdd');

  String get addData => get('addData');

  String get logoutTitle => get('logoutTitle');
  String get logoutMessage => get('logoutMessage');
  String get cancel => get('cancel');
  String get notLoggedIn => get('notLoggedIn');
  String get loggedOut => get('loggedOut');
  String get comingSoon => get('comingSoon');
  String get close => get('close');

  /// Bahasa Indonesia.
  static const AppStrings _id = AppStrings._({
    'settings': 'Pengaturan',
    'accountProfile': 'Akun & Profil',
    'language': 'Bahasa',
    'notifications': 'Notifikasi',
    'appearance': 'Tampilan Aplikasi',
    'light': 'Terang',
    'dark': 'Gelap',
    'system': 'Ikuti sistem',
    'about': 'Tentang Aplikasi',
    'version': 'Versi',
    'logout': 'Keluar',
    'indonesian': 'Bahasa Indonesia (ID)',
    'english': 'English (EN)',
    'navHome': 'Beranda',
    'navPortfolio': 'Portofolio',
    'navFavorite': 'Favorit',
    'navProfile': 'Profil',
    'navAdd': 'Tambah',
    'addData': 'Tambah data',
    'logoutTitle': 'Keluar dari akun?',
    'logoutMessage': 'Kamu perlu login lagi untuk menambah pengalaman.',
    'cancel': 'Batal',
    'notLoggedIn': 'Kamu belum login.',
    'loggedOut': 'Berhasil keluar.',
    'comingSoon': 'akan hadir di tahap berikutnya.',
    'close': 'Tutup',
    'notificationsOn': 'Aktifkan notifikasi',
    'noNotifications':
        'Belum ada notifikasi.\nNotifikasi muncul saat kamu menyimpan data.',
    'markAllRead': 'Tandai semua dibaca',
    'clearAll': 'Hapus semua',
    'justNow': 'Baru saja',
    'minutesAgo': 'mnt lalu',
    'hoursAgo': 'jam lalu',
    'daysAgo': 'hari lalu',

    // ----- Navigasi, beranda, dan halaman utama -----
    'Home': 'Beranda',
    'Add Education': 'Tambah Pendidikan',
    'My Education': 'Pendidikanku',
    'My Experience': 'Pengalamanku',
    'My Certification': 'Sertifikasiku',
    'Add Experience': 'Tambah Pengalaman',
    'Add Certification': 'Tambah Sertifikasi',
    'My Skills': 'Keahlianku',
    'Contact Me': 'Hubungi Saya',
    'About Me': 'Tentang Saya',
    'Login': 'Masuk',
    'Logout': 'Keluar',
    'loginSuccess': 'Berhasil masuk.',
    'loginNotifTitle': 'Berhasil masuk',
    'loginNotifBody': 'Selamat datang kembali di MyPortfolio.',
    'pressedButton': 'Kamu telah menekan tombol {name}!',
    'Education': 'Pendidikan',
    'Experience': 'Pengalaman',
    'Certifications': 'Sertifikasi',
    'items': 'item',
    'item': 'item',
    'heroGreeting': 'Hai, aku Alisa! 👋',
    'heroBody':
        'Mahasiswa Ilmu Komputer di Universitas Indonesia.\n'
        'Selamat datang di sudut kecilku di laut! 🌊\n',

    // ----- Profil dan Favorit -----
    'profile': 'Profil',
    'favorites': 'Favorit',
    'Computer Science Student': 'Mahasiswa Ilmu Komputer',
    'Kelas': 'Kelas',
    'Kampus': 'Kampus',
    'noFavorites': 'Belum ada pendidikan favorit.',
    'noFavoritesHint': 'Tekan ikon bintang di halaman detail untuk menandai.',

    // ----- Skills -----
    'skillsSubtitle':
        'Kumpulan kemampuan yang saya miliki '
        'dan terus saya kembangkan.',
    'Technical Skills': 'Keahlian Teknis',
    'Soft Skills': 'Soft Skills',
    'Tools & Others': 'Alat & Lainnya',
    'Teamwork': 'Kerja Sama Tim',
    'Communication': 'Komunikasi',
    'Problem Solving': 'Pemecahan Masalah',
    'Time Management': 'Manajemen Waktu',
    'Adaptability': 'Adaptabilitas',
    'Creativity': 'Kreativitas',
    'Leadership': 'Kepemimpinan',
    'Collaboration': 'Kolaborasi',

    // ----- About Me -----
    'aboutSubtitle': 'Sedikit cerita tentang saya\ndan perjalanan saya.',
    'aboutKicker': 'Ilmu Komputer · Universitas Indonesia',
    'aboutBio':
        'Mahasiswa Ilmu Komputer di Universitas Indonesia yang suka '
        'belajar, mencoba hal baru, dan mengembangkan kemampuan di bidang '
        'teknologi dan data.',
    'Program': 'Program',
    'studyProgram': 'S1 Ilmu Komputer',
    'linkFailed': 'tidak bisa dibuka. Alamatnya disalin:',
    'aboutEducationDesc':
        'Riwayat pendidikan dan pelatihan yang pernah saya ikuti.',
    'aboutExperienceDesc':
        'Organisasi dan kegiatan yang membentuk perjalanan saya.',
    'Achievements': 'Pencapaian',
    'aboutAchievementsDesc': 'Pencapaian dan penghargaan dari waktu ke waktu.',
    'Skills & Interests': 'Keahlian & Minat',
    'aboutSkillsDesc':
        'Kemampuan, tools yang dikuasai, dan hal yang saya sukai.',
    'profileNotLoggedIn': 'Belum login',
    'profileLoginHint': 'Login untuk melihat profil akunmu.',
    'profileLoadFailed': 'Gagal memuat profil.',
    'retry': 'Coba lagi',
  });

  /// Bahasa Inggris.
  static const AppStrings _en = AppStrings._({
    'settings': 'Settings',
    'accountProfile': 'Account & Profile',
    'language': 'Language',
    'notifications': 'Notifications',
    'appearance': 'App Appearance',
    'light': 'Light',
    'dark': 'Dark',
    'system': 'Follow system',
    'about': 'About the App',
    'version': 'Version',
    'logout': 'Log out',
    'indonesian': 'Bahasa Indonesia (ID)',
    'english': 'English (EN)',
    'navHome': 'Home',
    'navPortfolio': 'Portfolio',
    'navFavorite': 'Favorites',
    'navProfile': 'Profile',
    'navAdd': 'Add',
    'addData': 'Add data',
    'logoutTitle': 'Log out?',
    'logoutMessage': 'You will need to log in again to add experience.',
    'cancel': 'Cancel',
    'notLoggedIn': 'You are not logged in.',
    'loggedOut': 'Logged out.',
    'comingSoon': 'is coming in a later stage.',
    'close': 'Close',
    'notificationsOn': 'Enable notifications',
    'noNotifications': 'No notifications yet.\nThey appear when you save data.',
    'markAllRead': 'Mark all as read',
    'clearAll': 'Clear all',
    'justNow': 'Just now',
    'minutesAgo': 'min ago',
    'hoursAgo': 'h ago',
    'daysAgo': 'd ago',

    // ----- Navigation, home, and main pages -----
    'Home': 'Home',
    'Add Education': 'Add Education',
    'My Education': 'My Education',
    'My Experience': 'My Experience',
    'My Certification': 'My Certifications',
    'Add Experience': 'Add Experience',
    'Add Certification': 'Add Certification',
    'My Skills': 'My Skills',
    'Contact Me': 'Contact Me',
    'About Me': 'About Me',
    'Login': 'Login',
    'Logout': 'Log out',
    'loginSuccess': 'Logged in.',
    'loginNotifTitle': 'Logged in',
    'loginNotifBody': 'Welcome back to MyPortfolio.',
    'pressedButton': 'You pressed the {name} button!',
    'Education': 'Education',
    'Experience': 'Experience',
    'Certifications': 'Certifications',
    'items': 'items',
    'item': 'item',
    'heroGreeting': "Hi, I'm Alisa! 👋",
    'heroBody':
        'Computer Science student at Universitas Indonesia.\n'
        'Welcome to my little corner of the sea! 🌊\n',

    // ----- Profile and Favorites -----
    'profile': 'Profile',
    'favorites': 'Favorites',
    'Computer Science Student': 'Computer Science Student',
    'Kelas': 'Class',
    'Kampus': 'Campus',
    'noFavorites': 'No favorite education yet.',
    'noFavoritesHint': 'Tap the star icon on the detail page to add one.',

    // ----- Skills -----
    'skillsSubtitle':
        'A collection of skills I have '
        'and keep developing.',
    'Technical Skills': 'Technical Skills',
    'Soft Skills': 'Soft Skills',
    'Tools & Others': 'Tools & Others',
    'Teamwork': 'Teamwork',
    'Communication': 'Communication',
    'Problem Solving': 'Problem Solving',
    'Time Management': 'Time Management',
    'Adaptability': 'Adaptability',
    'Creativity': 'Creativity',
    'Leadership': 'Leadership',
    'Collaboration': 'Collaboration',

    // ----- About Me -----
    'aboutSubtitle': 'A little about me\nand my journey.',
    'aboutKicker': 'Computer Science · Universitas Indonesia',
    'aboutBio':
        'Computer Science student at Universitas Indonesia who is '
        'interested in learning, exploring new things, and developing skills '
        'in technology and data.',
    'Program': 'Program',
    'studyProgram': 'B.Sc. in Computer Science',
    'linkFailed': "couldn't be opened. The address was copied:",
    'aboutEducationDesc': 'The education and training I have taken part in.',
    'aboutExperienceDesc':
        'Organizations and activities that shaped my journey.',
    'Achievements': 'Achievements',
    'aboutAchievementsDesc': 'Achievements and awards over time.',
    'Skills & Interests': 'Skills & Interests',
    'aboutSkillsDesc': 'Skills, tools I use, and things I enjoy.',
    'profileNotLoggedIn': 'Not logged in',
    'profileLoginHint': 'Log in to see your account profile.',
    'profileLoadFailed': 'Failed to load profile.',
    'retry': 'Retry',
  });
}
