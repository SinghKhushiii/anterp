class Validators {
  static String? required(String? value, [String label = 'Field']) => value == null || value.trim().isEmpty ? '$label is required' : null;
  static String? email(String? value) {
    final requiredError = required(value, 'Email');
    if (requiredError != null) return requiredError;
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value!.trim()) ? null : 'Enter a valid email';
  }
  static String? number(String? value, [String label = 'Number']) {
    final requiredError = required(value, label);
    if (requiredError != null) return requiredError;
    return num.tryParse(value!.trim()) == null ? '$label must be numeric' : null;
  }
}


