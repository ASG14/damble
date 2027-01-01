import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import 'job_info.dart';

/// پروفایل نیروی خدماتی: عنوان شغلی + اطلاعات شغلی
final class StaffProfile implements Profile {
  const StaffProfile({
    required this.userId,
    required this.gymId,
    required this.jobTitle,
    required this.job,
    required this.hiredAt,
  });

  @override
  final UserId userId;
  @override
  final String gymId;
  final String jobTitle;
  final JobInfo job;
  final DateTime hiredAt;

  @override
  String get kind => 'staff';
}
