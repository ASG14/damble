final class ClassSession {
  const ClassSession(
      {required this.id,
      required this.classId,
      required this.gymId,
      required this.startsAt,
      required this.endsAt});
  final String id;
  final String classId;
  final String gymId;
  final DateTime startsAt;
  final DateTime endsAt;
  bool get isCompleted => isCompletedAt(DateTime.now());
  bool isCompletedAt(DateTime now) => !now.isBefore(endsAt);
  String get weekdayLabel => const [
        'دوشنبه',
        'سه‌شنبه',
        'چهارشنبه',
        'پنجشنبه',
        'جمعه',
        'شنبه',
        'یکشنبه'
      ][startsAt.weekday - 1];
  ClassSession copyWith({DateTime? startsAt, DateTime? endsAt}) => ClassSession(
      id: id,
      classId: classId,
      gymId: gymId,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt);
}

final class ClassSessionDraft {
  const ClassSessionDraft({required this.startsAt, required this.endsAt});
  final DateTime startsAt;
  final DateTime endsAt;
}
