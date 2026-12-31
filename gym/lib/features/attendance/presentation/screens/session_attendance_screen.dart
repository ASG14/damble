import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../classes/domain/class_session.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../enrollments/domain/enrollment.dart';
import '../../../enrollments/presentation/providers/enrollments_providers.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/attendance_record.dart';
import '../providers/attendance_providers.dart';

class SessionAttendanceScreen extends ConsumerWidget {
  const SessionAttendanceScreen(
      {super.key, required this.classId, required this.sessionId});

  final String classId;
  final String sessionId;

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
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (_, __) => const Center(child: Text('خطا در دریافت اطلاعات')),
          data: (gymClass) {
            if (gymClass == null) {
              return const Center(child: Text('کلاس یافت نشد'));
            }
            ClassSession? session;
            for (final item in gymClass.sessions) {
              if (item.id == sessionId) {
                session = item;
                break;
              }
            }
            if (session == null) {
              return const Center(child: Text('جلسه یافت نشد'));
            }
            final current = session;
            final people = {
              for (final p in athletes.valueOrNull ?? <PersonRecord>[])
                p.user.id: p
            };
            final active = (enroll.valueOrNull ?? <Enrollment>[])
                .where((e) => e.status == EnrollmentStatus.active)
                .toList();
            final marked = records.valueOrNull ?? <AttendanceRecord>[];

            return ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              children: [
                CupertinoListSection.insetGrouped(
                  header: Text(gymClass.title),
                  footer: current.isCompletedAt(now)
                      ? const Text(
                          'این جلسه پایان یافته است؛ امکان اصلاح دستی سوابق همچنان فعال است.')
                      : null,
                  children: [
                    InfoRow(
                      label: 'تاریخ',
                      value:
                          '${formatJalaliLong(current.startsAt)} · ${current.weekdayLabel}',
                    ),
                    InfoRow(
                      label: 'ساعت',
                      value:
                          '${_hm(current.startsAt)} تا ${_hm(current.endsAt)}',
                    ),
                  ],
                ),
                if (enroll.isLoading || athletes.isLoading || records.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.s4),
                    child: Center(child: CupertinoActivityIndicator()),
                  ),
                if (active.isEmpty && !enroll.isLoading)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    child: Text(
                      'ورزشکار ثبت‌نام‌شده‌ای برای این جلسه وجود ندارد.',
                      style: AppText.caption(context),
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (active.isNotEmpty)
                  CupertinoListSection.insetGrouped(
                    header: Text(
                        'ورزشکاران · ${toPersianDigits('${active.length}')} نفر'),
                    children: [
                      for (final e in active)
                        _athleteRow(
                          context,
                          ref,
                          e,
                          people[e.athleteId],
                          _recordFor(marked, e.athleteId),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  AttendanceRecord? _recordFor(List<AttendanceRecord> marked, UserId id) {
    for (final r in marked) {
      if (r.athleteId == id) return r;
    }
    return null;
  }

  Widget _athleteRow(
    BuildContext context,
    WidgetRef ref,
    Enrollment enrollment,
    PersonRecord? person,
    AttendanceRecord? record,
  ) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(person?.user.fullName ?? 'ورزشکار حذف‌شده', style: AppText.body),
          const SizedBox(height: AppSpacing.s1),
          Text(
            record == null
                ? 'ثبت نشده'
                : '${record.status.label} · ثبت ${formatJalaliLong(record.recordedAt)}',
            style: AppText.caption(context),
          ),
          const SizedBox(height: AppSpacing.s2),
          CupertinoSlidingSegmentedControl<AttendanceStatus>(
            groupValue: record?.status,
            onValueChanged: (value) {
              if (value != null) _set(ref, enrollment.athleteId, value);
            },
            children: const {
              AttendanceStatus.present: Text('حاضر'),
              AttendanceStatus.absent: Text('غایب'),
            },
          ),
        ],
      ),
    );
  }

  Future<void> _set(
      WidgetRef ref, UserId athleteId, AttendanceStatus status) async {
    await ref.read(attendanceRepositoryProvider).setStatus(
          gymId: ref.read(currentGymIdProvider),
          classId: classId,
          sessionId: sessionId,
          athleteId: athleteId,
          status: status,
        );
    ref.invalidate(sessionAttendanceProvider('$classId|$sessionId'));
  }
}

String _hm(DateTime d) => toPersianDigits(
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}');
