// validasi murni buat form, balikin pesan error atau null kalau valid
class FormValidators {
  const FormValidators._();

  static String? requiredText(
    String? value, {
    required String fieldName,
    int? maxLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '$fieldName tidak boleh kosong!';
    }
    if (maxLength != null && text.length > maxLength) {
      return '$fieldName maksimal $maxLength karakter!';
    }
    return null;
  }

  // opsional, tapi kalau diisi harus http/https dan ada host
  static String? optionalUrl(
    String? value, {
    required String fieldName,
    int maxLength = 500,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    if (text.length > maxLength) {
      return '$fieldName maksimal $maxLength karakter!';
    }
    final uri = Uri.tryParse(text);
    final isValid =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.contains('.') &&
        !text.contains(' ');
    if (!isValid) {
      return '$fieldName harus berupa URL valid (diawali http:// atau https://)!';
    }
    return null;
  }

  static String? requiredUrl(
    String? value, {
    required String fieldName,
    int maxLength = 500,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '$fieldName tidak boleh kosong!';
    }
    return optionalUrl(value, fieldName: fieldName, maxLength: maxLength);
  }

  static String? requiredEmail(String? value, {int maxLength = 254}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email tidak boleh kosong!';
    }
    if (text.length > maxLength) {
      return 'Email maksimal $maxLength karakter!';
    }
    final isValid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text);
    if (!isValid) {
      return 'Format email tidak valid!';
    }
    return null;
  }

  static String? requiredDate(DateTime? date, {required String fieldName}) {
    if (date == null) {
      return '$fieldName harus dipilih!';
    }
    return null;
  }

  static String? dateOrder(DateTime? start, DateTime? end) {
    if (start == null || end == null) {
      return null;
    }
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    if (endDay.isBefore(startDay)) {
      return 'Tanggal selesai tidak boleh sebelum tanggal mulai!';
    }
    return null;
  }

  // aturan username bawaan Django
  static String? username(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Username tidak boleh kosong!';
    }
    if (text.length < 3) {
      return 'Username minimal 3 karakter!';
    }
    if (text.length > 150) {
      return 'Username maksimal 150 karakter!';
    }
    if (!RegExp(r'^[\w.@+-]+$').hasMatch(text)) {
      return 'Username hanya boleh huruf, angka, dan . @ + - _';
    }
    return null;
  }

  // spasi di tepi tidak dipangkas, bagian dari password
  static String? password(String? value, {int minLength = 8}) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi tidak boleh kosong!';
    }
    if (value.length < minLength) {
      return 'Kata sandi minimal $minLength karakter!';
    }
    return null;
  }

  static String? confirmPassword(String? value, String? original) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi kata sandi tidak boleh kosong!';
    }
    if (value != original) {
      return 'Konfirmasi kata sandi tidak sama!';
    }
    return null;
  }
}
