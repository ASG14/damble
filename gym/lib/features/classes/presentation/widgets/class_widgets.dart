import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../attendance/presentation/providers/attendance_providers.dart';
import '../../domain/class_session.dart';
import '../../domain/gym_class.dart';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatHm(DateTime d) => toPersianDigits(
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}');

/// بازه‌ی تاریخ دوره: از اولین تا آخرین جلسه.
String classDateRange(GymClass c) {
  if (c.sessions.isEmpty) return 'بدون جلسه';
  final sorted = [...c.sessions]
    ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  return '${formatJalaliLong(sorted.first.startsAt)} تا '
      '${formatJalaliLong(sorted.last.startsAt)}';
}

/// جلسه‌ای از یک کلاس که در روز جاری برگزار می‌شود.
class TodayEntry {
  const TodayEntry(this.gymClass, this.session);
  final GymClass gymClass;
  final ClassSession session;
}

List<TodayEntry> todayEntries(List<GymClass> classes, DateTime now) {
  final entries = <TodayEntry>[];
  for (final c in classes) {
    for (final s in c.sessions) {
      if (isSameDay(s.startsAt, now)) entries.add(TodayEntry(c, s));
    }
  }
  entries.sort((a, b) => a.session.startsAt.compareTo(b.session.startsAt));
  return entries;
}

/// نشان وضعیت حضور و غیاب یک جلسه: ثبت شده یا ثبت نشده.
class AttendanceChip extends ConsumerWidget {
  const AttendanceChip({
    super.key,
    required this.classId,
    required this.sessionId,
  });

  final String classId;
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recorded =
        ref.watch(sessionRecordedProvider('$classId|$sessionId'));
    return recorded.when(
      loading: () => Text('…', style: AppText.caption(context)),
      error: (_, __) => Text('وضعیت نامشخص', style: AppText.caption(context)),
      data: (done) => _StatusChip(done: done),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final color = done ? c.success : c.warning;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          done
              ? CupertinoIcons.check_mark_circled_solid
              : CupertinoIcons.clock_fill,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          done ? 'حضور و غیاب ثبت شده' : 'حضور و غیاب ثبت نشده',
          style: AppText.caption(context)
              .copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// سکشن افقی کلاس‌های امروز با شمارش آن‌ها.
class TodayClassesStrip extends StatelessWidget {
  const TodayClassesStrip({
    super.key,
    required this.entries,
    required this.onTap,
  });

  final List<TodayEntry> entries;
  final void Function(TodayEntry entry) onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final classCount = entries.map((e) => e.gymClass.id).toSet().length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Icon(CupertinoIcons.calendar_today, size: 18, color: c.accent),
              const SizedBox(width: 6),
              Text(
                'کلاس‌های امروز: ${toPersianDigits('$classCount')}',
                style: AppText.heading,
              ),
            ],
          ),
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'امروز کلاسی برنامه‌ریزی نشده است.',
              style: AppText.caption(context),
            ),
          )
        else
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: entries.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final entry = entries[i];
                return GestureDetector(
                  onTap: () => onTap(entry),
                  child: Container(
                    width: 220,
                    padding: const EdgeInsets.all(AppSpacing.s3),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.gymClass.title,
                          style: AppText.heading,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${formatHm(entry.session.startsAt)} تا ${formatHm(entry.session.endsAt)}',
                          style: AppText.caption(context),
                        ),
                        AttendanceChip(
                          classId: entry.gymClass.id,
                          sessionId: entry.session.id,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
