class Validators {
  Validators._();

  static String? requiredField(String? value, {String? fieldName}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '${fieldName ?? 'This field'} is required';
    return null;
  }

  static String? minLength(String? value, int min, {String? fieldName}) {
    final v = value?.trim() ?? '';
    if (v.length < min) {
      return '${fieldName ?? 'This field'} must be at least $min characters';
    }
    return null;
  }

  static String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Phone is required';
    final digits = v.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.length < 8) return 'Enter a valid phone number';
    return null;
  }
}

