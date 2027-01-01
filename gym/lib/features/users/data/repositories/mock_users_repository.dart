import 'dart:math' as math;
import '../../../../core/domain/user/user.dart';
import '../../../../core/utils/format.dart';
import '../../domain/models/person_draft.dart';
import '../../domain/models/person_kind.dart';
import '../../domain/models/person_record.dart';
import '../../domain/models/athlete_info.dart';
import '../../domain/models/job_info.dart';
import '../../domain/models/staff_profile.dart';
import '../../domain/repositories/users_repository.dart';

/// پیاده‌سازی موقت با داده‌ی نمونه. بعداً با کلاینت API جایگزین می‌شود.
class MockUsersRepository implements UsersRepository {
  MockUsersRepository() {
    const names = [
      'امیر حسینی',
      'نازنین کریمی',
      'علی رضایی',
      'سارا احمدی',
      'محمد توکلی',
      'مریم نوری',
      'حامد صادقی',
      'زهرا محمدی',
      'پویا اکبری',
      'نگار جعفری',
      'کیان موسوی',
      'یلدا سلیمی',
      'بهنام فلاح',
      'الهام شریفی',
      'روزبه مرادی',
      'ستاره قاسمی',
      'آرش یوسفی',
      'مهسا رستمی',
      'سینا عباسی',
      'شیما حیدری',
      'فرهاد کاظمی',
      'پریسا امینی',
      'میلاد زارعی',
      'ترانه بهرامی',
    ];
    for (var i = 0; i < names.length; i++) {
      final id = UserId('u${i + 1}');
      final kind = switch (i % 4) {
        0 => PersonKind.staff,
        1 => PersonKind.coach,
        _ => PersonKind.athlete,
      };
      final draft = PersonDraft(
        kind: kind,
        fullName: names[i],
        phone: '0912${(1000000 + i * 37).toString().padLeft(7, '0')}',
        gender: i.isEven ? Gender.male : Gender.female,
        birthDate: DateTime(1980 + i % 20, 1 + i % 12, 1 + i % 27),
        status: i % 7 == 0 ? UserStatus.suspended : UserStatus.active,
        nationalCode: '00${(1000000 + i * 7919) % 100000000}'.padLeft(10, '0'),
        province: 'تهران',
        city: 'تهران',
        address: 'خیابان نمونه، پلاک ${i + 1}',
        heightCm: 160 + i % 25,
        weightKg: 55 + i % 30,
        hasIllness: i % 5 == 0,
        illnessNote: i % 5 == 0 ? 'آسم خفیف' : '',
        hasSurgery: i % 6 == 0,
        surgeryNote: i % 6 == 0 ? 'آپاندیس' : '',
        insurance: SportsInsuranceStatus.values[i % 3],
        disciplines: const ['بدنسازی', 'تغذیه ورزشی'],
        jobTitle: kJobTitles[i % kJobTitles.length],
        professionalHistory: '۵ سال سابقه‌ی فعالیت',
        educationDocs: const ['مدرک دیپلم'],
        professionalDocs: const ['گواهی مربیگری'],
        fixedIncome: 25000000 + i * 1000000,
        commissionPercent: 5 + i % 5,
      );
      _records.add(PersonRecord(
        user: draft.toUser(
            id: id, createdAt: DateTime(2025, 1, 1).add(Duration(days: i))),
        profile: draft.toProfile(id: id, gymId: 'gym-1'),
      ));
    }
    _seq = names.length + 1;
  }

  static const _pageSize = 8;
  static const _latency = Duration(milliseconds: 300);

  final _records = <PersonRecord>[];
  int _seq = 1;

  int _indexOf({required String gymId, required UserId id}) {
    final i = _records.indexWhere(
      (record) => record.user.id == id && record.profile.gymId == gymId,
    );
    if (i == -1) {
      throw const UsersException('کاربر مورد نظر در این باشگاه یافت نشد.');
    }
    return i;
  }

  void _ensurePhoneFree(
    String phone, {
    required String gymId,
    UserId? exceptId,
  }) {
    final taken = _records.any(
      (record) =>
          record.profile.gymId == gymId &&
          record.user.phone == phone &&
          record.user.id != exceptId,
    );
    if (taken) {
      throw const UsersException(
          'این شماره موبایل قبلاً در این باشگاه ثبت شده است.');
    }
  }

  @override
  Future<UsersPage> fetchPage({
    required String gymId,
    required PersonKind kind,
    String query = '',
    int? cursor,
  }) async {
    await Future<void>.delayed(_latency);
    final q = query.trim();
    final filtered = _records
        .where((r) =>
            r.profile.gymId == gymId &&
            r.kind == kind &&
            (q.isEmpty ||
                r.user.fullName.contains(q) ||
                r.user.phone.contains(toEnglishDigits(q))))
        .toList()
      ..sort((a, b) => b.user.createdAt.compareTo(a.user.createdAt));

    final from = math.min(cursor ?? 0, filtered.length);
    final to = math.min(from + _pageSize, filtered.length);
    return UsersPage(
      items: filtered.sublist(from, to),
      nextCursor: to < filtered.length ? to : null,
    );
  }

  @override
  Future<List<PersonRecord>> fetchAll({
    required String gymId,
    required PersonKind kind,
  }) async {
    await Future<void>.delayed(_latency);
    return _records
        .where((record) => record.profile.gymId == gymId && record.kind == kind)
        .toList(growable: false);
  }

  @override
  Future<PersonRecord> getById(
      {required String gymId, required UserId id}) async {
    await Future<void>.delayed(_latency);
    return _records[_indexOf(gymId: gymId, id: id)];
  }

  @override
  Future<PersonRecord> create(
      {required String gymId, required PersonDraft draft}) async {
    await Future<void>.delayed(_latency);
    _ensurePhoneFree(draft.phone, gymId: gymId);
    final id = UserId('u${_seq++}');
    final record = PersonRecord(
      user: draft.toUser(id: id, createdAt: DateTime.now()),
      profile: draft.toProfile(id: id, gymId: gymId),
    );
    _records.add(record);
    return record;
  }

  @override
  Future<PersonRecord> update({
    required String gymId,
    required UserId id,
    required PersonDraft draft,
  }) async {
    await Future<void>.delayed(_latency);
    final index = _indexOf(gymId: gymId, id: id);
    _ensurePhoneFree(draft.phone, gymId: gymId, exceptId: id);
    final old = _records[index];
    final updated = PersonRecord(
      user: draft.toUser(
        id: id,
        createdAt: old.user.createdAt,
        avatarUrl: old.user.avatarUrl,
      ),
      profile: draft.toProfile(
        id: id,
        gymId: gymId,
        hiredAt: old.profile is StaffProfile
            ? (old.profile as StaffProfile).hiredAt
            : null,
      ),
    );
    _records[index] = updated;
    return updated;
  }

  @override
  Future<PersonRecord> changeKind({
    required String gymId,
    required UserId id,
    required PersonKind kind,
  }) async {
    await Future<void>.delayed(_latency);
    final index = _indexOf(gymId: gymId, id: id);
    final current = _records[index];
    if (current.kind == kind) return current;

    final draft = PersonDraft.fromUser(current.user, kind);
    final updated = PersonRecord(
      user: current.user,
      profile: draft.toProfile(id: id, gymId: gymId),
    );
    _records[index] = updated;
    return updated;
  }

  @override
  Future<PersonRecord> updateStatus({
    required String gymId,
    required UserId id,
    required UserStatus status,
  }) async {
    await Future<void>.delayed(_latency);
    final index = _indexOf(gymId: gymId, id: id);
    final current = _records[index];
    final updated = PersonRecord(
      user: current.user.copyWith(status: status),
      profile: current.profile,
    );
    _records[index] = updated;
    return updated;
  }

  @override
  Future<void> delete({required String gymId, required UserId id}) async {
    await Future<void>.delayed(_latency);
    final index = _indexOf(gymId: gymId, id: id);
    _records.removeAt(index);
  }
}
