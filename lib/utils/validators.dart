// lib/utils/validators.dart
// Input validation helpers

class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-\+]'), '');
    if (cleaned.length < 9) {
      return 'Please enter a valid phone number';
    }
    final kenyanPhone = RegExp(r'^(07|01|2547|2541|\+2547|\+2541)\d{8}$');
    if (!kenyanPhone.hasMatch(value.trim())) {
      return 'Enter a valid Kenyan phone number (e.g. 0712345678)';
    }
    return null;
  }

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? numberPlate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your number plate';
    }
    // Kenyan plates: KDD 123A, KAA 000A, etc.
    final plateRegex = RegExp(r'^K[A-Z]{2}\s?\d{3}[A-Z]$', caseSensitive: false);
    if (!plateRegex.hasMatch(value.trim())) {
      return 'Enter a valid Kenyan plate (e.g. KDD 123A)';
    }
    return null;
  }
}

