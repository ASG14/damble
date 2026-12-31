import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../classes/presentation/providers/classes_providers.dart';

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final now =
        ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(largeTitle: Text('حضور و غیاب')),
          classes.when(
            loading: () => const SliverFillRemaining(
                child: Center(child: CupertinoActivityIndicator())),
            error: (_, __) => const SliverFillRemaining(
                child: Center(child: Text('خطا در دریافت کلاس‌ها'))),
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
                      footer: active.isEmpty
                          ? const Text('کلاس فعالی وجود ندارد.')
                          : const Text(
                              'برای ثبت حضور، کلاس را باز کرده و جلسه‌ی موردنظر را انتخاب کنید.'),
                      children: [
                        for (final c in active)
                          CupertinoListTile(
                            onTap: () => context.push('/attendance/${c.id}'),
                            title: Text(c.title),
                            subtitle: Text(
                              '${toPersianDigits('${c.sessions.length}')} جلسه · '
                              '${toPersianDigits('${c.coachIds.length}')} مربی',
                              style: AppText.caption(context),
                            ),
                            trailing: const CupertinoListTileChevron(),
                          ),
                      ],
                    ),
                    if (archived.isNotEmpty)
                      CupertinoListSection.insetGrouped(
                        header: const Text('آرشیو کلاس‌های پایان‌یافته'),
                        children: [
                          for (final c in archived)
                            CupertinoListTile(
                              onTap: () => context.push('/attendance/${c.id}'),
                              title: Text(c.title),
                              subtitle: Text('پایان‌یافته',
                                  style: AppText.caption(context)),
                              trailing: const CupertinoListTileChevron(),
                            ),
                        ],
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
}
