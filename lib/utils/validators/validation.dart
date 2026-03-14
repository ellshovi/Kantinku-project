class Validator {

  /// Empty Field Validation
  static String? validateEmptyText(String? fieldName, String? value) {
    if (value == null || value.isEmpty) {
      return '$fieldName diperlukan';
    }
    return null;
  }

  /// Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email diperlukan';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }

    return null;
  }

  /// Password Validation
  static String? validatePasswordDetailed(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi diperlukan.';
    }

    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Kata sandi harus mengandung huruf besar.';
    }

    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Kata sandi harus mengandung huruf kecil.';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Kata sandi harus mengandung angka.';
    }

    return null;
  }

  /// Price Validation
  static String? validatePrice(String? value) {
    if (value == null || value.isEmpty) {
      return 'Harga diperlukan';
    }

    final price = int.tryParse(value);
    if (price == null) {
      return 'Harga harus berupa angka';
    }

    if (price < 0) {
      return 'Harga tidak boleh negatif';
    }

    if (price < 100) {
      return 'Harga minimal Rp100';
    }

    return null;
  }
}