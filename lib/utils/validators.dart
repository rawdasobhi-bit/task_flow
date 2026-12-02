class Validators {
  static String? name(String? v) {
    if (v == null || v.trim().length < 2) return 'Enter your name';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter your email';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Enter your password';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirm(String? v, String original) {
    if (v != original) return 'Passwords do not match';
    return null;
  }

  static String? code(String? v) {
    if (v == null || v.trim().length != 6) return 'Enter the 6-digit code';
    return null;
  }
}