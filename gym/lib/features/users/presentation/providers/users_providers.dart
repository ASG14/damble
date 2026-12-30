import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../data/repositories/mock_users_repository.dart';
import '../../domain/models/person_kind.dart';
import '../../domain/models/person_record.dart';
import '../../domain/repositories/users_repository.dart';

final usersRepositoryProvider =
    Provider<UsersRepository>((ref) => MockUsersRepository());

final userDetailProvider =
    FutureProvider.autoDispose.family<PersonRecord, UserId>((ref, id) {
  return ref.watch(usersRepositoryProvider).getById(
        gymId: ref.watch(currentGymIdProvider),
        id: id,
      );
});

/// فهرست مربیان؛ برای انتخاب مربی در کلاس‌ها استفاده می‌شود
final coachesProvider = FutureProvider<List<PersonRecord>>((ref) {
  return ref.watch(usersRepositoryProvider).fetchAll(
        gymId: ref.watch(currentGymIdProvider),
        kind: PersonKind.coach,
      );
});

/// فهرست ورزشکاران؛ برای مدیریت ثبت‌نام کلاس‌ها استفاده می‌شود.
final athletesProvider = FutureProvider<List<PersonRecord>>((ref) {
  return ref.watch(usersRepositoryProvider).fetchAll(
        gymId: ref.watch(currentGymIdProvider),
        kind: PersonKind.athlete,
      );
});
