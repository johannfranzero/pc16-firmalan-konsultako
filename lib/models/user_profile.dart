/// The resident using the app. There is no real account: the profile is
/// stored on the phone only.
class UserProfile {
  final String fullName;
  final String email;
  final String phone;
  final String barangay;
  final DateTime? birthDate;

  const UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.barangay,
    this.birthDate,
  });

  /// First name only, used in the Home greeting.
  String get firstName => fullName.trim().split(' ').first;

  /// Up to two initials, e.g. "Juan Dela Cruz" -> "JD".
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  /// Age in whole years, or null when no birth date is saved.
  int? get age {
    final birth = birthDate;
    if (birth == null) return null;
    final now = DateTime.now();
    var years = now.year - birth.year;
    final hadBirthday = now.month > birth.month ||
        (now.month == birth.month && now.day >= birth.day);
    if (!hadBirthday) years--;
    return years;
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? barangay,
    DateTime? birthDate,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      barangay: barangay ?? this.barangay,
      birthDate: birthDate ?? this.birthDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'barangay': barangay,
        'birthDate': birthDate?.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        barangay: json['barangay'] as String,
        birthDate: json['birthDate'] == null
            ? null
            : DateTime.parse(json['birthDate'] as String),
      );
}
