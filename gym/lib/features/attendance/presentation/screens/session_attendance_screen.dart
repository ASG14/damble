import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/navigation/app_top_bar.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../classes/domain/class_session.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../classes/presentation/widgets/class_widgets.dart';
import '../../../enrollments/domain/enrollment.dart';
import '../../../enrollments/presentation/providers/enrollments_providers.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/attendance_record.dart';
import '../providers/attendance_providers.dart';

/// حضور و غیاب یک جلسه. انتخاب‌ها ابتدا محلی است و با «ثبت نهایی» یکجا ذخیره و قفل می‌شوند.
class SessionAttendanceScreen extends ConsumerStatefulWidget {
  const SessionAttendanceScreen({
    super.key,
    required this.classId,
    required this.sessionId,
  });

  final String classId;
  final String sessionId;

  @override
  ConsumerState<SessionAttendanceScreen> createState() =>
      _SessionAttendanceScreenState();
}

class _SessionAttendanceScreenState
    extends ConsumerState<SessionAttendanceScreen> {
  final Map<UserId, AttendanceStatus> _draft = {};
  bool _submitting = false;

  String get _key => '${widget.classId}|${widget.sessionId}';

  @override
  Widget build(BuildContext context) {
    final c = ref.watch(classDetailProvider(widget.classId));
    final enroll = ref.watch(classEnrollmentsProvider(widget.classId));
    final athletes = ref.watch(athletesProvider);
    final records = ref.watch(sessionAttendanceProvider(_key));

    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'حضور و غیاب جلسه'),
      child: SafeArea(
        child: c.when(
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (_, __) => const Center(child: Text('خطا در دریافت اطلاعات')),
          data: (gymClass) {
            if (gymClass == null) {
              return const Center(child: Text('کلاس یافت نشد'));
            }
            ClassSession? session;
            for (final s in gymClass.sessions) {
              if (s.id == widget.sessionId) session = s;
            }
            if (session == null) {
              return const Center(child: Text('جلسه یافت نشد'));
            }
            final current = session;
            final people = {
              for (final p in athletes.valueOrNull ?? const <PersonRecord>[])
                p.user.id: p
            };
            final active = (enroll.valueOrNull ?? const <Enrollment>[])
                .where((e) => e.status == EnrollmentStatus.active)
                .toList();
            final marked = records.valueOrNull ?? const <AttendanceRecord>[];
            final locked = marked.isNotEmpty;

            AttendanceStatus? statusOf(UserId id) {
              if (locked) {
                for (final r in marked) {
                  if (r.athleteId == id) return r.status;
                }
                return null;
              }
              return _draft[id];
            }

            final done = active.where((e) => statusOf(e.athleteId) != null).length;
            final canSubmit = !locked && active.isNotEmpty && done == active.length;

            return ListView(
              padding: EdgeInsets.only(top: navBarInset(context), bottom: AppSpacing.s8),
              children: [
                CupertinoListSection.insetGrouped(
                  header: Text(gymClass.title),
                  footer: locked
                      ? const Text('حضور و غیاب ثبت شده و قابل تغییر نیست.')
                      : null,
                  children: [
                    InfoRow(
                      label: 'تاریخ',
                      value:
                          '${formatJalaliLong(current.startsAt)} · ${current.weekdayLabel}',
                    ),
                    InfoRow(
                      label: 'ساعت',
                      value: '${formatHm(current.startsAt)} تا ${formatHm(current.endsAt)}',
                    ),
                  ],
                ),
                if (enroll.isLoading || athletes.isLoading || records.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.s4),
                    child: Center(child: CupertinoActivityIndicator()),
                  )
                else if (active.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    child: Text(
                      'ورزشکار ثبت‌نام‌شده‌ای برای این جلسه وجود ندارد.',
                      style: AppText.caption(context),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  CupertinoListSection.insetGrouped(
                    header: Text(
                        'ورزشکاران · ${toPersianDigits('$done')} از ${toPersianDigits('${active.length}')}'),
                    children: [
                      for (final e in active)
                        _athleteRow(
                          e,
                          people[e.athleteId]?.user.fullName ?? 'ورزشکار حذف‌شده',
                          statusOf(e.athleteId),
                          locked,
                        ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: locked
                      ? AppSecondaryButton(
                          label: 'بازگشت',
                          onPressed: () => _back(context),
                        )
                      : AppPrimaryButton(
                          label: 'ثبت نهایی و بازگشت',
                          icon: CupertinoIcons.checkmark_alt,
                          onPressed: canSubmit && !_submitting
                              ? () => _submit(active)
                              : null,
                        ),
                ),
                if (!locked && active.isNotEmpty && !canSubmit)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(
                      'برای ثبت نهایی، وضعیت همه‌ی ورزشکاران باید مشخص شود.',
                      style: AppText.caption(context),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _athleteRow(
    Enrollment enrollment,
    String name,
    AttendanceStatus? status,
    bool locked,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(name,
                style: AppText.body, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          _RadioChoice(
            label: 'حاضر',
            color: AppColors.of(context).success,
            selected: status == AttendanceStatus.present,
            enabled: !locked,
            onTap: () => setState(() => _draft[enrollment.athleteId] = AttendanceStatus.present),
          ),
          const SizedBox(width: AppSpacing.s3),
          _RadioChoice(
            label: 'غایب',
            color: AppColors.of(context).danger,
            selected: status == AttendanceStatus.absent,
            enabled: !locked,
            onTap: () => setState(() => _draft[enrollment.athleteId] = AttendanceStatus.absent),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(List<Enrollment> active) async {
    setState(() => _submitting = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final gymId = ref.read(currentGymIdProvider);
      for (final e in active) {
        final status = _draft[e.athleteId];
        if (status == null) continue;
        await repo.setStatus(
          gymId: gymId,
          classId: widget.classId,
          sessionId: widget.sessionId,
          athleteId: e.athleteId,
          status: status,
        );
      }
      ref.invalidate(sessionAttendanceProvider(_key));
      ref.invalidate(sessionRecordedProvider(_key));
      if (mounted) _back(context);
    } catch (_) {
      if (mounted) await showAppMessage(context, 'ثبت حضور و غیاب ناموفق بود.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/classes/${widget.classId}');
    }
  }
}

/// دکمه‌ی رادیویی سبز/قرمز برای انتخاب حاضر یا غایب
class _RadioChoice extends StatelessWidget {
  const _RadioChoice({
    required this.label,
    required this.color,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            selected
                ? CupertinoIcons.largecircle_fill_circle
                : CupertinoIcons.circle,
            size: 22,
            color: selected ? color : c.tertiaryLabel,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppText.caption(context).copyWith(
              color: selected ? color : null,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
