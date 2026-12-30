import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../enrollments/presentation/providers/enrollments_providers.dart';
import '../../../users/presentation/providers/users_providers.dart';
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
            trailing: CupertinoButton(
                color: AppColors.blue3,
                borderRadius: BorderRadius.circular(10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                onPressed: () => context.push('/classes/$classId/enrollments'),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(CupertinoIcons.person_add,
                      size: 15, color: AppColors.neutral1),
                  SizedBox(width: 5),
                  Text('افزودن عضو',
                      style: TextStyle(color: AppColors.neutral1))
                ]))),
        child: SafeArea(
            child: c.when(
                loading: () =>
                    const Center(child: CupertinoActivityIndicator()),
                error: (_, __) =>
                    const Center(child: Text('خطا در دریافت کلاس')),
                data: (gymClass) {
                  if (gymClass == null)
                    return const Center(child: Text('کلاس یافت نشد'));
                  final people = coaches.valueOrNull ?? [];
                  final coachNames = gymClass.coachIds.map((id) {
                    for (final p in people) {
                      if (p.user.id == id) return p.user.fullName;
                    }
                    return 'مربی حذف‌شده';
                  }).join('، ');
                  final active = gymClass.isCompletedAt(now);
                  final upcoming = gymClass.sessions
                      .where((s) => !s.isCompletedAt(now))
                      .toList()
                    ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
                  final archived = gymClass.sessions
                      .where((s) => s.isCompletedAt(now))
                      .toList()
                    ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
                  return ListView(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      children: [
                        Text(gymClass.title, style: AppText.title),
                        const SizedBox(height: 8),
                        Text(gymClass.description, style: AppText.body),
                        const SizedBox(height: 12),
                        Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                                color: AppColors.neutral2,
                                borderRadius: BorderRadius.circular(12)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('مربیان: $coachNames'),
                                  const SizedBox(height: 6),
                                  count.when(
                                      data: (n) => Text(
                                          'اعضا: ${toPersianDigits('$n')} از ${toPersianDigits('${gymClass.capacity}')} نفر'),
                                      loading: () => const Text('اعضا: ...'),
                                      error: (_, __) =>
                                          Text('ظرفیت: ${gymClass.capacity}')),
                                  const SizedBox(height: 6),
                                  Text(
                                      'شهریه: ${formatToman(gymClass.priceToman)}'),
                                  const SizedBox(height: 6),
                                  Text(
                                      'وضعیت: ${active ? 'پایان‌یافته' : 'فعال'}')
                                ])),
                        const SizedBox(height: 20),
                        Text('جلسات', style: AppText.heading),
                        if (upcoming.isEmpty)
                          const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text('جلسه پیش‌رو وجود ندارد.')),
                        for (final s in upcoming) _sessionCard(context, s),
                        if (archived.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text('آرشیو جلسات پایان‌یافته',
                              style: AppText.heading),
                          for (final s in archived) _sessionCard(context, s)
                        ]
                      ]);
                })));
  }

  Widget _sessionCard(BuildContext context, dynamic s) => CupertinoListTile(
      onTap: () => context.push('/classes/$classId/sessions/${s.id}'),
      title: Text(formatJalaliLong(s.startsAt)),
      subtitle: Text(
          '${s.weekdayLabel} · ${toPersianDigits('${s.startsAt.hour.toString().padLeft(2, '0')}:${s.startsAt.minute.toString().padLeft(2, '0')}')} تا ${toPersianDigits('${s.endsAt.hour.toString().padLeft(2, '0')}:${s.endsAt.minute.toString().padLeft(2, '0')}')}'),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(
            s.isCompletedAt(DateTime.now()) ? 'پایان‌یافته' : 'برنامه‌ریزی‌شده',
            style: AppText.caption),
        const Icon(CupertinoIcons.chevron_left, size: 16)
      ]));
}
