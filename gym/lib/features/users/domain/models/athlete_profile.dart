import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';

/// پروفایل ورزشکار
final class AthleteProfile implements Profile {
  const AthleteProfile({
    required this.userId,
    required this.gymId,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
  });

  @override
  final UserId userId;
  @override
  final String gymId;
  final int heightCm;
  final int weightKg;
  final String goal;

  @override
  String get kind => 'athlete';
}
