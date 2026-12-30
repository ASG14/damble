import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/utils/format.dart';
import '../../users/domain/models/person_record.dart';
import '../../users/presentation/providers/users_providers.dart';
import '../domain/gym_class.dart';
import 'providers/classes_providers.dart';
import '../../enrollments/presentation/providers/enrollments_providers.dart';

class ClassesPage extends ConsumerWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final coaches = ref.watch(coachesProvider);

    String coachName(GymClass gymClass) {
      final list = coaches.valueOrNull ?? const <PersonRecord>[];
      for (final record in list) {
        if (record.user.id == gymClass.coachId) return record.user.fullName;
      }
      return '—';
    }

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('دوره‌ها و کلاس‌ها'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => context.push('/classes/new'),
              child: const Icon(CupertinoIcons.add),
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
                    child: const Text('خطا در بارگذاری؛ تلاش مجدد'),
                  ),
                ),
              ),
            ],
            data: (list) {
              if (list.isEmpty) {
                return const <Widget>[
                  SliverFillRemaining(
                    child: Center(child: Text('هنوز کلاسی ثبت نشده است.')),
                  ),
                ];
              }
              return <Widget>[
                SliverToBoxAdapter(
                  child: CupertinoListSection.insetGrouped(
                    children: [
                      for (final gymClass in list)
                        CupertinoListTile(
                          onTap: () => context.push('/classes/${gymClass.id}/enrollments'),
                          title: Text(gymClass.title),
                          subtitle: Text(
                            '${gymClass.description}\n'
                            'مربی: ${coachName(gymClass)} · '
                            '${gymClass.weekday} ${toPersianDigits(gymClass.startTime)} · '
                            '${toPersianDigits('${gymClass.durationMinutes}')} دقیقه',
                          ),
                          additionalInfo: Text(formatToman(gymClass.priceToman)),
                          trailing: Consumer(
                            builder: (context, ref, _) {
                              final count = ref.watch(classEnrollmentCountProvider(gymClass.id));
                              return count.when(
                                loading: () => const CupertinoActivityIndicator(),
                                error: (_, __) => Text('—/${toPersianDigits('${gymClass.capacity}')}'),
                                data: (enrolled) => Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('${toPersianDigits('$enrolled')}/${toPersianDigits('${gymClass.capacity}')}'),
                                    const SizedBox(width: 6),
                                    const Icon(CupertinoIcons.chevron_left, size: 14),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ];
            },
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4),
              child: Text(
                'عدد کنار هر کلاس، تعداد ثبت‌نام‌شده از ظرفیت کل را نشان می‌دهد.',
                style: AppText.caption,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
