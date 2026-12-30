import '../../../core/domain/user/user.dart';

/// داده‌های ورودی برای ایجاد کلاس جدید.
final class GymClassDraft {
  const GymClassDraft({
    required this.title,
    required this.description,
    required this.coachId,
    required this.weekday,
    required this.startTime,
    required this.durationMinutes,
    required this.capacity,
    required this.priceToman,
  });

  final String title;
  final String description;
  final UserId coachId;
  final String weekday;
  final String startTime;
  final int durationMinutes;
  final int capacity;
  final int priceToman;
}
