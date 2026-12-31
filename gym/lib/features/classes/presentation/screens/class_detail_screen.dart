import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../enrollments/presentation/providers/enrollments_providers.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/class_session.dart';
import '../providers/classes_providers.dart';

class ClassDetailScreen extends ConsumerWidget {
  const ClassDetailScreen({super.key, required this.classId});

  final String classId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now =
        ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
    final c = ref.watch(classDetailProvider(classId));
    final coaches = ref.watch(coachesProvider);
    final count = ref.watch(classEnrollmentCountProvider(classId));

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('اطلاعات کلاس'),
        trailing: AppAddButton(
          label: 'افزودن عضو',
          icon: CupertinoIcons.person_add,
          onPressed: () => context.push('/classes/$classId/enrollments'),
        ),
      ),
      child: SafeArea(
        child: c.when(
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (_, __) => const Center(child: Text('خطا در دریافت کلاس')),
          data: (gymClass) {
            if (gymClass == null) {
              return const Center(child: Text('کلاس یافت نشد'));
            }
            final people = coaches.valueOrNull ?? [];
            final coachNames = gymClass.coachIds.map((id) {
              for (final p in people) {
                if (p.user.id == id) return p.user.fullName;
              }
              return 'مربی حذف‌شده';
            }).join('، ');
            final completed = gymClass.isCompletedAt(now);
            final upcoming = gymClass.sessions
                .where((s) => !s.isCompletedAt(now))
                .toList()
              ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
            final archived = gymClass.sessions
                .where((s) => s.isCompletedAt(now))
                .toList()
              ..sort((a, b) => b.startsAt.compareTo(a.startsAt));

            return ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              children: [
                CupertinoListSection.insetGrouped(
                  header: Text(gymClass.title),
                  footer: gymClass.description.isEmpty
                      ? null
                      : Text(gymClass.description),
                  children: [
                    InfoRow(label: 'مربیان', value: coachNames),
                    count.when(
                      data: (n) => InfoRow(
                        label: 'اعضا',
                        value:
                            '${toPersianDigits('$n')} از ${toPersianDigits('${gymClass.capacity}')} نفر',
                      ),
                      loading: () => const InfoRow(label: 'اعضا', value: '...'),
                      error: (_, __) => InfoRow(
                        label: 'ظرفیت',
                        value: '${toPersianDigits('${gymClass.capacity}')} نفر',
                      ),
                    ),
                    InfoRow(
                      label: 'شهریه',
                      value: formatToman(gymClass.priceToman),
                    ),
                    InfoRow(
                      label: 'وضعیت',
                      value: completed ? 'پایان‌یافته' : 'فعال',
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: const Text('جلسات'),
                  footer: upcoming.isEmpty
                      ? const Text('جلسه پیش‌رو وجود ندارد.')
                      : null,
                  children: [
                    for (final s in upcoming) _sessionTile(context, s, now),
                  ],
                ),
                if (archived.isNotEmpty)
                  CupertinoListSection.insetGrouped(
                    header: const Text('آرشیو جلسات پایان‌یافته'),
                    children: [
                      for (final s in archived) _sessionTile(context, s, now),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _sessionTile(BuildContext context, ClassSession s, DateTime now) =>
      CupertinoListTile(
        onTap: () => context.push('/classes/$classId/sessions/${s.id}'),
        title: Text(formatJalaliLong(s.startsAt)),
        subtitle: Text(
          '${s.weekdayLabel} · ${_hm(s.startsAt)} تا ${_hm(s.endsAt)}',
          style: AppText.caption(context),
        ),
        additionalInfo: Text(
          s.isCompletedAt(now) ? 'پایان‌یافته' : 'برنامه‌ریزی‌شده',
          style: AppText.caption(context),
        ),
        trailing: const CupertinoListTileChevron(),
      );
}

String _hm(DateTime d) => toPersianDigits(
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}');
