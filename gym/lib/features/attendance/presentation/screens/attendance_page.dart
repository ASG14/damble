
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../classes/domain/gym_class.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final coaches = ref.watch(coachesProvider);
    final coachNames = {
      for (final PersonRecord person in coaches.valueOrNull ?? const [])
        person.user.id: person.user.fullName,
    };

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(
            largeTitle: Text('حضور و غیاب'),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text(
                'کلاس موردنظر را انتخاب کنید و وضعیت حضور ورزشکاران را ثبت کنید.',
                style: AppText.caption,
              ),
            ),
          ),
          ...classes.when(
            loading: () => const <Widget>[
              SliverFillRemaining(
                child: Center(child: CupertinoActivityIndicator()),
              ),
            ],
            error: (_, __) => <Widget>[
              SliverFillRemaining(
                child: Center(
                  child: CupertinoButton(
                    onPressed: () => ref.invalidate(classesProvider),
                    child: const Text('خطا در دریافت کلاس‌ها؛ تلاش مجدد'),
                  ),
                ),
              ),
            ],
            data: (items) {
              final activeItems = items.where((item) => item.isActive).toList();
              if (activeItems.isEmpty) {
                return const <Widget>[
                  SliverFillRemaining(
                    child: Center(child: Text('کلاس فعالی برای نمایش وجود ندارد.')),
                  ),
                ];
              }
              return <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      for (final gymClass in activeItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _AttendanceClassCard(
                            gymClass: gymClass,
                            coachName: coachNames[gymClass.coachId] ?? '—',
                            onTap: () => context.push(
                              '/attendance/${gymClass.id}',
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }
}

class _AttendanceClassCard extends StatelessWidget {
  const _AttendanceClassCard({
    required this.gymClass,
    required this.coachName,
    required this.onTap,
  });

  final GymClass gymClass;
  final String coachName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.neutral1,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.separator),
        ),
        child: Row(
          children: [
            const Icon(CupertinoIcons.calendar,
                color: AppColors.blue3, size: 28),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gymClass.title, style: AppText.heading),
                  const SizedBox(height: 4),
                  Text(
                    'مربی: $coachName · ${gymClass.weekday} ${toPersianDigits(gymClass.startTime)}',
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            const Icon(CupertinoIcons.chevron_left,
                color: AppColors.neutral3),
          ],
        ),
      ),
    );
  }
}
