import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import 'athlete_info.dart';
import 'athlete_profile.dart';
import 'coach_profile.dart';
import 'job_info.dart';
import 'person_kind.dart';
import 'person_record.dart';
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
    this.nationalCode,
    this.province,
    this.city,
    this.address,
    // اطلاعات ورزشی
    this.heightCm = 0,
    this.weightKg = 0,
    this.hasIllness = false,
    this.illnessNote = '',
    this.hasSurgery = false,
    this.surgeryNote = '',
    this.insurance = SportsInsuranceStatus.notChecked,
    this.disciplines = const [],
    // اطلاعات شغلی
    this.jobTitle = '',
    this.professionalHistory = '',
    this.educationDocs = const [],
    this.professionalDocs = const [],
    this.fixedIncome = 0,
    this.commissionPercent = 0,
  });

  /// پیش‌نویس با اطلاعات کاربری فعلی؛ برای تغییر نقش استفاده می‌شود.
  factory PersonDraft.fromUser(User user, PersonKind kind) => PersonDraft(
        kind: kind,
        fullName: user.fullName,
        phone: user.phone,
        email: user.email,
        gender: user.gender,
        birthDate: user.birthDate,
        status: user.status,
        nationalCode: user.nationalCode,
        province: user.province,
        city: user.city,
        address: user.address,
      );

  final PersonKind kind;
  final String fullName;
  final String phone;
  final String? email;
  final Gender? gender;
  final DateTime? birthDate;
  final UserStatus status;
  final String? nationalCode;
  final String? province;
  final String? city;
  final String? address;

  final int heightCm;
  final int weightKg;
  final bool hasIllness;
  final String illnessNote;
  final bool hasSurgery;
  final String surgeryNote;
  final SportsInsuranceStatus insurance;
  final List<String> disciplines;

  final String jobTitle;
  final String professionalHistory;
  final List<String> educationDocs;
  final List<String> professionalDocs;
  final int fixedIncome;
  final int commissionPercent;

  User toUser({
    required UserId id,
    required DateTime createdAt,
    String? avatarUrl,
  }) {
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
      nationalCode: _orNull(nationalCode),
      province: _orNull(province),
      city: _orNull(city),
      address: _orNull(address),
    );
  }

  Profile toProfile({required UserId id, required String gymId, DateTime? hiredAt}) {
    final athlete = AthleteInfo(
      heightCm: heightCm,
      weightKg: weightKg,
      hasIllness: hasIllness,
      illnessNote: illnessNote.trim(),
      hasSurgery: hasSurgery,
      surgeryNote: surgeryNote.trim(),
      insurance: insurance,
      disciplines: disciplines,
    );
    final job = JobInfo(
      professionalHistory: professionalHistory.trim(),
      educationDocs: educationDocs,
      professionalDocs: professionalDocs,
      fixedIncome: fixedIncome,
      commissionPercent: commissionPercent,
    );
    return switch (kind) {
      PersonKind.staff => StaffProfile(
          userId: id,
          gymId: gymId,
          jobTitle: jobTitle,
          job: job,
          hiredAt: hiredAt ?? DateTime.now(),
        ),
      PersonKind.coach => CoachProfile(
          userId: id,
          gymId: gymId,
          athlete: athlete,
          job: job,
        ),
      PersonKind.athlete => AthleteProfile(
          userId: id,
          gymId: gymId,
          info: athlete,
        ),
    };
  }

  static String? _orNull(String? v) {
    final t = v?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }
}
