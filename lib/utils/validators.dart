/// Form validators shared by every form (R8).
///
/// Each one returns an error message to show under the field,
/// or null when the value is valid.
class Validators {
  Validators._();

  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $fieldName.';
    }
    return null;
  }

  static String? fullName(String? value) {
    final empty = required(value, 'full name');
    if (empty != null) return empty;
    final name = value!.trim();
    if (name.length < 3) return 'Name must be at least 3 letters.';
    if (!RegExp(r"^[a-zA-ZñÑ.' -]+$").hasMatch(name)) {
      return 'Name can only contain letters, spaces, dots and hyphens.';
    }
    return null;
  }

  static String? email(String? value) {
    final empty = required(value, 'email');
    if (empty != null) return empty;
    final ok = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(value!.trim());
    return ok ? null : 'Enter a valid email, like juan@example.com.';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password.';
    if (value.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  /// A new password must also contain a letter and a number.
  static String? newPassword(String? value) {
    final basic = password(value);
    if (basic != null) return basic;
    if (!RegExp(r'[A-Za-z]').hasMatch(value!) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Use at least one letter and one number.';
    }
    return null;
  }

  /// Philippine mobile number: 11 digits starting with 09.
  static String? phone(String? value) {
    final empty = required(value, 'mobile number');
    if (empty != null) return empty;
    final digits = value!.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^09\d{9}$').hasMatch(digits)) {
      return 'Use an 11-digit number that starts with 09.';
    }
    return null;
  }

  static String? age(String? value) {
    final empty = required(value, 'age');
    if (empty != null) return empty;
    final number = int.tryParse(value!.trim());
    if (number == null) return 'Age must be a whole number.';
    if (number < 0 || number > 120) return 'Enter an age from 0 to 120.';
    return null;
  }

  static String? reason(String? value) {
    final empty = required(value, 'reason for the visit');
    if (empty != null) return empty;
    if (value!.trim().length < 10) {
      return 'Please describe it in at least 10 characters.';
    }
    return null;
  }
}
