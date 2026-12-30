import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';

enum StaffRole {
  manager('مدیر'),
  receptionist('پذیرش'),
  accountant('حسابدار'),
  support('خدمات');

  const StaffRole(this.label);
  final String label;
}

/// پروفایل کارکن باشگاه
final class StaffProfile implements Profile {
  const StaffProfile({
    required this.userId,
    required this.gymId,
    required this.role,
    required this.jobDescription,
    required this.monthlySalary,
    required this.weeklyHours,
    required this.hiredAt,
  });

  @override
  final UserId userId;
  @override
  final String gymId;
  final StaffRole role;
  final String jobDescription;
  final int monthlySalary;
  final int weeklyHours;
  final DateTime hiredAt;

  @override
  String get kind => 'staff';
}
