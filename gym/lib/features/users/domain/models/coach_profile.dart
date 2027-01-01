import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import 'athlete_info.dart';
import 'job_info.dart';

/// پروفایل مربی: اطلاعات ورزشی + اطلاعات شغلی
final class CoachProfile implements Profile {
  const CoachProfile({
    required this.userId,
    required this.gymId,
    required this.athlete,
    required this.job,
  });

  @override
  final UserId userId;
  @override
  final String gymId;
  final AthleteInfo athlete;
  final JobInfo job;

  @override
  String get kind => 'coach';
}
