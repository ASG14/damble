enum Gender {
  male('مرد'),
  female('زن'),
  other('سایر');

  const Gender(this.label);
  final String label;
}

enum UserStatus {
  invited('دعوت‌شده'),
  active('فعال'),
  suspended('مسدود');

  const UserStatus(this.label);
  final String label;
}

final class UserId {
  const UserId(this.value);

  final String value;

  @override
  bool operator ==(Object other) => other is UserId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

/// هویت سراسری کاربر در پلتفرم. نقش‌ها و داده‌های سامانه‌ها در پروفایل‌ها هستند.
final class User {
  const User({
    required this.id,
    required this.fullName,
    required this.phone,
    this.email,
    this.avatarUrl,
    this.gender,
    this.birthDate,
    this.status = UserStatus.active,
    required this.createdAt,
    this.nationalCode,
    this.province,
    this.city,
    this.address,
  });

  final UserId id;
  final String fullName;
  final String phone;
  final String? email;
  final String? avatarUrl;
  final Gender? gender;
  final DateTime? birthDate;
  final UserStatus status;
  final DateTime createdAt;

  /// اطلاعات کاربری عمومی (برای همه‌ی کاربران)
  final String? nationalCode;
  final String? province;
  final String? city;
  final String? address;

  User copyWith({
    String? fullName,
    String? phone,
    String? email,
    String? avatarUrl,
    Gender? gender,
    DateTime? birthDate,
    UserStatus? status,
    String? nationalCode,
    String? province,
    String? city,
    String? address,
  }) =>
      User(
        id: id,
        nationalCode: nationalCode ?? this.nationalCode,
        province: province ?? this.province,
        city: city ?? this.city,
        address: address ?? this.address,
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        gender: gender ?? this.gender,
        birthDate: birthDate ?? this.birthDate,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is User && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
