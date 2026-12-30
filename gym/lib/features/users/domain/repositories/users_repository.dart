import '../../../../core/domain/user/user.dart';
import '../models/person_draft.dart';
import '../models/person_kind.dart';
import '../models/person_record.dart';

/// خطای قابل نمایش به کاربر (پیام فارسی)
final class UsersException implements Exception {
  const UsersException(this.message);
  final String message;
}

final class UsersPage {
  const UsersPage({required this.items, this.nextCursor});

  final List<PersonRecord> items;
  final int? nextCursor;
}

abstract interface class UsersRepository {
  /// فید صفحه‌بندی‌شده با فیلتر نوع و جستجو
  Future<UsersPage> fetchPage({
    required String gymId,
    required PersonKind kind,
    String query = '',
    int? cursor,
  });

  Future<List<PersonRecord>> fetchAll({
    required String gymId,
    required PersonKind kind,
  });

  Future<PersonRecord> getById({required String gymId, required UserId id});

  Future<PersonRecord> create(
      {required String gymId, required PersonDraft draft});

  Future<PersonRecord> update({
    required String gymId,
    required UserId id,
    required PersonDraft draft,
  });
}
