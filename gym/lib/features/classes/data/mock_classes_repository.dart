import '../../../core/domain/user/user.dart';
import '../domain/class_draft.dart';
import '../domain/gym_class.dart';

class MockClassesRepository implements ClassesRepository {
  final _classes = <GymClass>[
    GymClass(
      id: 'c1',
      gymId: 'gym-1',
      title: 'بدنسازی صبح',
      description: 'تمرین مقاومتی برای مبتدی‌ها',
      coachId: const UserId('u2'),
      weekday: 'شنبه',
      startTime: '07:30',
      durationMinutes: 60,
      capacity: 15,
      enrolled: 12,
      priceToman: 1200000,
    ),
    GymClass(
      id: 'c2',
      gymId: 'gym-1',
      title: 'یوگا عصرانه',
      description: 'انعطاف و تنفس برای کاهش استرس',
      coachId: const UserId('u6'),
      weekday: 'دوشنبه',
      startTime: '18:00',
      durationMinutes: 75,
      capacity: 10,
      enrolled: 10,
      priceToman: 900000,
    ),
  ];

  static const _weekdays = <String>{
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  };

  int _sequence = 3;

  @override
  Future<List<GymClass>> listClasses(String gymId) async {
    return List.unmodifiable(
      _classes.where((gymClass) => gymClass.gymId == gymId),
    );
  }

  @override
  Future<GymClass> createClass({
    required String gymId,
    required GymClassDraft draft,
  }) async {
    _validateDraft(draft);
    _ensureNoCoachScheduleConflict(gymId: gymId, draft: draft);

    final gymClass = GymClass(
      id: 'c${_sequence++}',
      gymId: gymId,
      title: draft.title.trim(),
      description: draft.description.trim(),
      coachId: draft.coachId,
      weekday: draft.weekday,
      startTime: draft.startTime,
      durationMinutes: draft.durationMinutes,
      capacity: draft.capacity,
      enrolled: 0,
      priceToman: draft.priceToman,
    );
    _classes.add(gymClass);
    return gymClass;
  }

  void _validateDraft(GymClassDraft draft) {
    if (draft.title.trim().length < 2) {
      throw const ClassesException('عنوان کلاس باید حداقل دو حرف باشد.');
    }
    if (!_weekdays.contains(draft.weekday)) {
      throw const ClassesException('روز برگزاری کلاس معتبر نیست.');
    }
    if (!_isValidTime(draft.startTime)) {
      throw const ClassesException('ساعت شروع کلاس معتبر نیست.');
    }
    if (draft.durationMinutes < 1 || draft.durationMinutes > 600) {
      throw const ClassesException('مدت کلاس باید بین ۱ تا ۶۰۰ دقیقه باشد.');
    }
    if (draft.capacity < 1) {
      throw const ClassesException('ظرفیت کلاس باید حداقل یک نفر باشد.');
    }
    if (draft.priceToman < 0) {
      throw const ClassesException('شهریه کلاس نمی‌تواند منفی باشد.');
    }
    final start = _minutesFromTime(draft.startTime);
    if (start + draft.durationMinutes > 24 * 60) {
      throw const ClassesException('زمان پایان کلاس نمی‌تواند از نیمه‌شب عبور کند.');
    }
  }

  void _ensureNoCoachScheduleConflict({
    required String gymId,
    required GymClassDraft draft,
  }) {
    final newStart = _minutesFromTime(draft.startTime);
    final newEnd = newStart + draft.durationMinutes;

    final hasConflict = _classes.any((existing) {
      if (existing.gymId != gymId ||
          existing.coachId != draft.coachId ||
          existing.weekday != draft.weekday) {
        return false;
      }
      final existingStart = _minutesFromTime(existing.startTime);
      final existingEnd = existingStart + existing.durationMinutes;
      return newStart < existingEnd && existingStart < newEnd;
    });

    if (hasConflict) {
      throw const ClassesException(
        'این مربی در بازه زمانی انتخاب‌شده کلاس دیگری دارد.',
      );
    }
  }

  bool _isValidTime(String value) =>
      RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(value);

  int _minutesFromTime(String value) {
    final parts = value.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}
