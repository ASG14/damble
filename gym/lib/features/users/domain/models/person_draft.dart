import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import 'athlete_profile.dart';
import 'coach_profile.dart';
import 'person_kind.dart';
import 'staff_profile.dart';

/// داده‌ی ورودی فرم افزودن و ویرایش. از آن User و پروفایل ساخته می‌شود.
final class PersonDraft {
  const PersonDraft({
    required this.kind,
    required this.fullName,
    required this.phone,
    this.email,
    this.gender,
    this.birthDate,
    this.status = UserStatus.active,
    this.staffRole = StaffRole.receptionist,
    this.jobDescription = '',
    this.monthlySalary = 0,
    this.weeklyHours = 0,
    this.specialties = const [],
    this.heightCm = 0,
    this.weightKg = 0,
    this.goal = '',
  });

  final PersonKind kind;
  final String fullName;
  final String phone;
  final String? email;
  final Gender? gender;
  final DateTime? birthDate;
  final UserStatus status;

  final StaffRole staffRole;
  final String jobDescription;
  final int monthlySalary;
  final int weeklyHours;

  final List<String> specialties;

  final int heightCm;
  final int weightKg;
  final String goal;

  User toUser(
      {required UserId id, required DateTime createdAt, String? avatarUrl}) {
    final mail = email?.trim();
    return User(
      id: id,
      fullName: fullName.trim(),
      phone: phone,
      email: (mail == null || mail.isEmpty) ? null : mail,
      avatarUrl: avatarUrl,
      gender: gender,
      birthDate: birthDate,
      status: status,
      createdAt: createdAt,
    );
  }

  Profile toProfile({required UserId id, required String gymId}) =>
      switch (kind) {
        PersonKind.staff => StaffProfile(
            userId: id,
            gymId: gymId,
            role: staffRole,
            jobDescription: jobDescription,
            monthlySalary: monthlySalary,
            weeklyHours: weeklyHours,
            hiredAt: DateTime.now(),
          ),
        PersonKind.coach => CoachProfile(
            userId: id,
            gymId: gymId,
            specialties: specialties,
          ),
        PersonKind.athlete => AthleteProfile(
            userId: id,
            gymId: gymId,
            heightCm: heightCm,
            weightKg: weightKg,
            goal: goal,
          ),
      };
}
