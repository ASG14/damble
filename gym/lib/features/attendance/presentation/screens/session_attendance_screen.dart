import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../../core/date/jalali.dart';
import '../../../classes/domain/class_session.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../enrollments/domain/enrollment.dart';
import '../../../enrollments/presentation/providers/enrollments_providers.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/attendance_record.dart';
import '../providers/attendance_providers.dart';

class SessionAttendanceScreen extends ConsumerWidget {
  const SessionAttendanceScreen(
      {super.key, required this.classId, required this.sessionId});
  final String classId, sessionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now =
        ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
    final c = ref.watch(classDetailProvider(classId));
    final enroll = ref.watch(classEnrollmentsProvider(classId));
    final athletes = ref.watch(athletesProvider);
    final records = ref.watch(sessionAttendanceProvider('$classId|$sessionId'));
    return CupertinoPageScaffold(
        navigationBar:
            const CupertinoNavigationBar(middle: Text('حضور و غیاب جلسه')),
        child: SafeArea(
            child: c.when(
                loading: () =>
                    const Center(child: CupertinoActivityIndicator()),
                error: (_, __) => const Center(child: Text('خطا')),
                data: (gymClass) {
                  if (gymClass == null)
                    return const Center(child: Text('کلاس یافت نشد'));
                  ClassSession? session;
                  for (final item in gymClass.sessions) {
                    if (item.id == sessionId) {
                      session = item;
                      break;
                    }
                  }
                  if (session == null)
                    return const Center(child: Text('جلسه یافت نشد'));
                  final people = {
                    for (final p in athletes.valueOrNull ?? []) p.user.id: p
                  };
                  final active = (enroll.valueOrNull ?? [])
                      .where((e) => e.status == EnrollmentStatus.active)
                      .toList();
                  final marked = records.valueOrNull ?? [];
                  return ListView(
                      padding: const EdgeInsets.all(AppSpacing.s3),
                      children: [
                        Text(gymClass.title, style: AppText.title),
                        Text(
                            '${formatJalaliLong(session.startsAt)} · ${session.weekdayLabel}',
                            style: AppText.body),
                        Text(
                            'ساعت ${session.startsAt.hour.toString().padLeft(2, '0')}:${session.startsAt.minute.toString().padLeft(2, '0')} تا ${session.endsAt.hour.toString().padLeft(2, '0')}:${session.endsAt.minute.toString().padLeft(2, '0')}',
                            style: AppText.caption),
                        const SizedBox(height: 14),
                        if (session.isCompletedAt(now))
                          const Text(
                              'این جلسه پایان یافته است؛ امکان اصلاح دستی سوابق همچنان فعال است.',
                              style: AppText.caption),
                        if (enroll.isLoading ||
                            athletes.isLoading ||
                            records.isLoading)
                          const Center(child: CupertinoActivityIndicator()),
                        for (final e in active) ...[
                          Builder(builder: (context) {
                            final person = people[e.athleteId];
                            AttendanceRecord? r;
                            for (final x in marked) {
                              if (x.athleteId == e.athleteId) r = x;
                            }
                            return CupertinoListTile(
                                title: Text(
                                    person?.user.fullName ?? 'ورزشکار حذف‌شده'),
                                subtitle: Text(r == null
                                    ? 'ثبت نشده'
                                    : '${r.status.label} · ثبت ${formatJalaliLong(r.recordedAt)}'),
                                trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CupertinoButton(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8),
                                          color: r?.status ==
                                                  AttendanceStatus.present
                                              ? AppColors.success
                                              : AppColors.neutral2,
                                          onPressed: () => _set(
                                              ref,
                                              e.athleteId,
                                              AttendanceStatus.present),
                                          child: Text('حاضر',
                                              style: TextStyle(
                                                  color: r?.status ==
                                                          AttendanceStatus
                                                              .present
                                                      ? AppColors.neutral1
                                                      : AppColors.neutral4))),
                                      const SizedBox(width: 5),
                                      CupertinoButton(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8),
                                          color: r?.status ==
                                                  AttendanceStatus.absent
                                              ? AppColors.error
                                              : AppColors.neutral2,
                                          onPressed: () => _set(
                                              ref,
                                              e.athleteId,
                                              AttendanceStatus.absent),
                                          child: Text('غایب',
                                              style: TextStyle(
                                                  color: r?.status ==
                                                          AttendanceStatus
                                                              .absent
                                                      ? AppColors.neutral1
                                                      : AppColors.neutral4)))
                                    ]));
                          })
                        ],
                        if (active.isEmpty && !enroll.isLoading)
                          const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                  'ورزشکار ثبت‌نام‌شده‌ای برای این جلسه وجود ندارد.'))
                      ]);
                })));
  }

  Future<void> _set(
      WidgetRef ref, dynamic athlete, AttendanceStatus status) async {
    await ref.read(attendanceRepositoryProvider).setStatus(
        gymId: ref.read(currentGymIdProvider),
        classId: classId,
        sessionId: sessionId,
        athleteId: athlete,
        status: status);
    ref.invalidate(sessionAttendanceProvider('$classId|$sessionId'));
  }
}
