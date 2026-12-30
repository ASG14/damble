import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';

/// پروفایل مربی
final class CoachProfile implements Profile {
  const CoachProfile({
    required this.userId,
    required this.gymId,
    required this.specialties,
  });

  @override
  final UserId userId;
  @override
  final String gymId;
  final List<String> specialties;

  @override
  String get kind => 'coach';
}
