import '../../../core/domain/user/user.dart';
import '../domain/class_draft.dart';
import '../domain/class_session.dart';
import '../domain/gym_class.dart';

class MockClassesRepository implements ClassesRepository {
  MockClassesRepository() {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day + 2, 7, 30);
    final second = DateTime(now.year, now.month, now.day + 5, 15);
    _classes.addAll([
      GymClass(
          id: 'c1',
          gymId: 'gym-1',
          title: 'بدنسازی صبح',
          description: 'تمرین مقاومتی برای مبتدی‌ها',
          coachIds: const [UserId('u2')],
          sessions: [
            ClassSession(
                id: 's1',
                classId: 'c1',
                gymId: 'gym-1',
                startsAt: first,
                endsAt: first.add(const Duration(hours: 1))),
            ClassSession(
                id: 's2',
                classId: 'c1',
                gymId: 'gym-1',
                startsAt: second,
                endsAt: second.add(const Duration(hours: 1)))
          ],
          capacity: 15,
          enrolled: 12,
          priceToman: 1200000),
      GymClass(
          id: 'c2',
          gymId: 'gym-1',
          title: 'یوگا عصرانه',
          description: 'انعطاف و تنفس برای کاهش استرس',
          coachIds: const [UserId('u6')],
          sessions: [
            ClassSession(
                id: 's3',
                classId: 'c2',
                gymId: 'gym-1',
                startsAt: first.add(const Duration(days: 1)),
                endsAt:
                    first.add(const Duration(days: 1, hours: 1, minutes: 15)))
          ],
          capacity: 10,
          enrolled: 10,
          priceToman: 900000),
    ]);
  }
  final List<GymClass> _classes = [];
  int _classSeq = 3, _sessionSeq = 4;
  @override
  Future<List<GymClass>> listClasses(String gymId) async =>
      List.unmodifiable(_classes.where((c) => c.gymId == gymId));
  @override
  Future<GymClass?> getClass(
      {required String gymId, required String classId}) async {
    for (final c in _classes) {
      if (c.gymId == gymId && c.id == classId) return c;
    }
    return null;
  }

  @override
  Future<GymClass> createClass(
      {required String gymId, required GymClassDraft draft}) async {
    if (draft.title.trim().length < 2) {
      throw const ClassesException('عنوان کلاس باید حداقل دو حرف باشد.');
    }
    if (draft.coachIds.isEmpty) {
      throw const ClassesException('حداقل یک مربی انتخاب کنید.');
    }
    if (draft.sessions.isEmpty) {
      throw const ClassesException('حداقل یک جلسه برای کلاس تعریف کنید.');
    }
    if (draft.capacity < 1 || draft.priceToman < 0) {
      throw const ClassesException('ظرفیت یا شهریه معتبر نیست.');
    }
    final ordered = [...draft.sessions]
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    for (var i = 0; i < ordered.length; i++) {
      final s = ordered[i];
      if (!s.endsAt.isAfter(s.startsAt)) {
        throw const ClassesException(
            'ساعت پایان هر جلسه باید بعد از ساعت شروع باشد.');
      }
      if (i > 0 && s.startsAt.isBefore(ordered[i - 1].endsAt)) {
        throw const ClassesException(
            'زمان جلسات یک کلاس نباید با هم تداخل داشته باشد.');
      }
    }
    final id = 'c${_classSeq++}';
    final sessions = ordered
        .map((s) => ClassSession(
            id: 's${_sessionSeq++}',
            classId: id,
            gymId: gymId,
            startsAt: s.startsAt,
            endsAt: s.endsAt))
        .toList();
    final result = GymClass(
        id: id,
        gymId: gymId,
        title: draft.title.trim(),
        description: draft.description.trim(),
        coachIds: List.unmodifiable(draft.coachIds),
        sessions: List.unmodifiable(sessions),
        capacity: draft.capacity,
        enrolled: 0,
        priceToman: draft.priceToman);
    _classes.add(result);
    return result;
  }
}
