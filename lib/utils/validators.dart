class Validators {
  static String? requiredText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!pattern.hasMatch(value.trim())) {
      return 'Invalid email format';
    }
    return null;
  }

  static String? phone10(String? value, {String label = 'Phone number'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final pattern = RegExp(r'^\d{10}$');
    if (!pattern.hasMatch(value.trim())) {
      return '$label must contain exactly 10 digits';
    }
    return null;
  }

  static String? positiveNumber(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = num.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return '$label must be a positive number';
    }
    return null;
  }
}
