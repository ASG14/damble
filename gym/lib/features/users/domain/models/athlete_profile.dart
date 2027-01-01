import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import 'athlete_info.dart';

/// پروفایل ورزشکار: اطلاعات ورزشی
final class AthleteProfile implements Profile {
  const AthleteProfile({
    required this.userId,
    required this.gymId,
    required this.info,
  });

  @override
  final UserId userId;
  @override
  final String gymId;
  final AthleteInfo info;

  @override
  String get kind => 'athlete';
}
