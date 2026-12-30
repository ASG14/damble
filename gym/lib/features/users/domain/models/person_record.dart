import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import 'person_kind.dart';

/// یک فرد به‌همراه پروفایل او در باشگاه جاری
final class PersonRecord {
  const PersonRecord({required this.user, required this.profile});

  final User user;
  final Profile profile;

  PersonKind get kind => PersonKind.fromCode(profile.kind);
}
