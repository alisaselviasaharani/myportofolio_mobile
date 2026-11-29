/// Pemformat tanggal/periode sederhana (tanpa paket `intl`).
const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Mengubah [date] menjadi teks seperti `5 Nov 2026`.
String formatDate(DateTime date) {
  return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
}

/// Mengubah [date] menjadi teks bulan-tahun seperti `Sep 2023`.
String formatMonthYear(DateTime date) {
  return '${_monthNames[date.month - 1]} ${date.year}';
}

/// Menyusun teks periode dari [start] dan [end] (opsional).
///
/// Jika [end] kosong atau jatuh pada hari yang sama dengan [start], hasilnya
/// satu tanggal saja. Hasilnya selalu jauh di bawah batas 50 karakter pada
/// field `period` di model Django.
String formatPeriod(DateTime start, DateTime? end) {
  if (end == null) {
    return formatDate(start);
  }
  final sameDay =
      start.year == end.year &&
      start.month == end.month &&
      start.day == end.day;
  if (sameDay) {
    return formatDate(start);
  }
  return '${formatDate(start)} - ${formatDate(end)}';
}

/// Periode bulan-tahun untuk daftar pendidikan, misalnya `Sep 2023 – Jun 2027`.
///
/// Jika [end] kosong: `Sep 2023 – Sekarang` saat [isCurrent], atau hanya
/// `Sep 2023` jika sudah tidak aktif.
String formatMonthPeriod(
  DateTime start,
  DateTime? end, {
  bool isCurrent = false,
}) {
  final from = formatMonthYear(start);
  if (end != null) {
    return '$from – ${formatMonthYear(end)}';
  }
  return isCurrent ? '$from – Sekarang' : from;
}

/// Membaca kembali teks hasil [formatPeriod], misalnya `5 Nov 2026` atau
/// `5 Nov 2026 - 10 Des 2026`. Mengembalikan `null` jika formatnya tidak
/// dikenali (misalnya periode yang diketik manual di Django).
({DateTime start, DateTime? end})? parsePeriod(String text) {
  final parts = text.trim().split(RegExp(r'\s+-\s+'));
  if (parts.isEmpty || parts.length > 2) {
    return null;
  }
  final start = _parseDate(parts.first);
  if (start == null) {
    return null;
  }
  if (parts.length == 1) {
    return (start: start, end: null);
  }
  final end = _parseDate(parts.last);
  if (end == null) {
    return null;
  }
  return (start: start, end: end);
}

DateTime? _parseDate(String text) {
  final match = RegExp(r'^(\d{1,2}) (\S+) (\d{4})$').firstMatch(text.trim());
  if (match == null) {
    return null;
  }
  final month = _monthNames.indexOf(match.group(2)!);
  if (month == -1) {
    return null;
  }
  final day = int.parse(match.group(1)!);
  final date = DateTime(int.parse(match.group(3)!), month + 1, day);
  // Menolak tanggal yang tidak ada (misalnya 31 Feb) karena DateTime menggulung.
  return date.day == day ? date : null;
}

/// Membaca teks bulan-tahun seperti `Jun 2027` menjadi tanggal 1 bulan itu.
/// Mengembalikan `null` jika formatnya tidak dikenali.
DateTime? parseMonthYear(String text) {
  final match = RegExp(r'^(\S+)\s+(\d{4})$').firstMatch(text.trim());
  if (match == null) {
    return null;
  }
  final name = match.group(1)!.toLowerCase();
  final month = _monthNames.indexWhere((m) => m.toLowerCase() == name);
  if (month == -1) {
    return null;
  }
  return DateTime(int.parse(match.group(2)!), month + 1);
}

const Map<String, int> _anyMonth = {
  'jan': 1,
  'januari': 1,
  'january': 1,
  'feb': 2,
  'februari': 2,
  'pebruari': 2,
  'february': 2,
  'mar': 3,
  'maret': 3,
  'march': 3,
  'apr': 4,
  'april': 4,
  'mei': 5,
  'may': 5,
  'jun': 6,
  'juni': 6,
  'june': 6,
  'jul': 7,
  'juli': 7,
  'july': 7,
  'agu': 8,
  'agt': 8,
  'agustus': 8,
  'aug': 8,
  'august': 8,
  'sep': 9,
  'sept': 9,
  'september': 9,
  'okt': 10,
  'oktober': 10,
  'oct': 10,
  'october': 10,
  'nov': 11,
  'november': 11,
  'des': 12,
  'desember': 12,
  'dec': 12,
  'december': 12,
};

/// `true` jika [period] menandakan pendidikan/pengalaman yang masih berjalan.
///
/// Periode di Django berupa teks bebas, jadi pembacanya sengaja toleran:
/// - kata `Sekarang`, `Saat ini`, `Present`, `Now`, `Aktif` -> berjalan;
/// - tanggal akhir (bagian setelah `-`, `–`, `s/d`, `sampai`, `to`) yang belum
///   lewat -> berjalan, baik ditulis `Jun 2027`, `27 November 2027`,
///   `June 2027`, maupun hanya `2027` (dianggap berakhir 31 Desember).
bool isPeriodOngoing(String period, {DateTime? now}) {
  final text = period.trim().toLowerCase();
  if (text.isEmpty) {
    return false;
  }
  if (RegExp(r'sekarang|saat ini|present|\bnow\b|berjalan|\baktif\b|current')
      .hasMatch(text)) {
    return true;
  }
  final parts = text.split(
    RegExp(r'\s*[–—-]\s*|\s+(?:s/d|s\.d\.|sd|sampai|hingga|to|until)\s+'),
  );
  if (parts.length < 2) {
    return false;
  }
  final last = parts.last;
  final yearMatches = RegExp(r'(?:19|20)\d{2}').allMatches(last).toList();
  if (yearMatches.isEmpty) {
    return false;
  }
  final year = int.parse(yearMatches.last.group(0)!);

  int? month;
  for (final word in RegExp(r'[a-z]+').allMatches(last)) {
    final found = _anyMonth[word.group(0)!];
    if (found != null) {
      month = found;
      break;
    }
  }
  final dayMatch = RegExp(r'(?<!\d)(\d{1,2})(?!\d)').firstMatch(last);

  final DateTime end;
  if (month == null) {
    end = DateTime(year, 12, 31);
  } else if (dayMatch != null) {
    end = DateTime(year, month, int.parse(dayMatch.group(1)!));
  } else {
    end = DateTime(year, month + 1, 0); // hari terakhir bulan itu
  }
  final today = now ?? DateTime.now();
  return !end.isBefore(DateTime(today.year, today.month, today.day));
}
