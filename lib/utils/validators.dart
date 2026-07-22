/// Reusable form-field validators.
class Validators {
  Validators._();

  /// Validates that a value is not null or empty.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates that a mobile number is exactly 10 digits.
  static String? validateMobileNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    final digits = value.trim().replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      return 'Mobile number must be exactly 10 digits';
    }
    return null;
  }

  /// Validates an Aadhaar number (exactly 12 digits).
  /// Optional field — empty or null values are considered valid.
  static String? validateAadhaar(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }
    final digits = value.trim().replaceAll(RegExp(r'\D'), '');
    if (digits.length != 12) {
      return 'Aadhaar number must be exactly 12 digits';
    }
    return null;
  }

  /// Validates that the land area is a positive number.
  static String? validateLandArea(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Land area is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'Please enter a valid number';
    }
    if (parsed <= 0) {
      return 'Land area must be a positive number';
    }
    return null;
  }

  /// Validates an email address.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  /// Validates that a name field is: minimum 2 characters, letters and spaces only.
  /// Supports Unicode scripts (Devanagari, Gurmukhi, etc.) for Indian names.
  static String? validateName(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    if (!RegExp(r'^[\p{L}\s]+$', unicode: true).hasMatch(trimmed)) {
      return '$fieldName can only contain letters and spaces';
    }
    return null;
  }
}
