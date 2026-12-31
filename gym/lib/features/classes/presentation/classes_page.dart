import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_buttons.dart';
import '../domain/gym_class.dart';
import 'providers/classes_providers.dart';

class ClassesPage extends ConsumerWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(classesProvider);
    final now =
        ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('دوره‌ها و کلاس‌ها'),
            trailing: AppAddButton(
              label: 'افزودن کلاس',
              onPressed: () => context.push('/classes/new'),
            ),
          ),
          data.when(
            loading: () => const SliverFillRemaining(
                child: Center(child: CupertinoActivityIndicator())),
            error: (_, __) => SliverFillRemaining(
              child: Center(
                child: CupertinoButton(
                  onPressed: () => ref.invalidate(classesProvider),
                  child: const Text('بارگذاری مجدد'),
                ),
              ),
            ),
            data: (items) {
              final active = items.where((c) => !c.isCompletedAt(now)).toList()
                ..sort((a, b) => (a.endsAt ?? DateTime(1900))
                    .compareTo(b.endsAt ?? DateTime(1900)));
              final archived = items.where((c) => c.isCompletedAt(now)).toList()
                ..sort((a, b) => (b.endsAt ?? DateTime(1900))
                    .compareTo(a.endsAt ?? DateTime(1900)));
              return SliverToBoxAdapter(
                child: Column(
                  children: [
                    CupertinoListSection.insetGrouped(
                      header: const Text('کلاس‌های فعال'),
                      children: active.isEmpty
                          ? [
                              CupertinoListTile(
                                title: Text(
                                  'کلاس فعالی ثبت نشده است.',
                                  style: AppText.caption(context),
                                ),
                              ),
                            ]
                          : [for (final c in active) _tile(context, c)],
                    ),
                    if (archived.isNotEmpty)
                      CupertinoListSection.insetGrouped(
                        header: const Text('آرشیو کلاس‌های پایان‌یافته'),
                        children: [for (final c in archived) _tile(context, c)],
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, GymClass c) => CupertinoListTile(
        onTap: () => context.push('/classes/${c.id}'),
        title: Text(c.title),
        subtitle: Text(
          '${toPersianDigits('${c.sessions.length}')} جلسه · '
          '${toPersianDigits('${c.coachIds.length}')} مربی · '
          'ظرفیت ${toPersianDigits('${c.capacity}')} نفر',
          style: AppText.caption(context),
        ),
        additionalInfo: Text(formatToman(c.priceToman), style: AppText.body),
        trailing: const CupertinoListTileChevron(),
      );
}
