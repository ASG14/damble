import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/utils/format.dart';
import '../../../classes/domain/gym_class.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../classes/presentation/widgets/class_widgets.dart';

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final now =
        ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
    final items = classes.valueOrNull ?? const <GymClass>[];
    final active = items.where((c) => !c.isCompletedAt(now)).toList()
      ..sort((a, b) => (a.endsAt ?? DateTime(1900))
          .compareTo(b.endsAt ?? DateTime(1900)));

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('حضور و غیاب'),
            leading: appMenuLeading(context),
          ),
          SliverToBoxAdapter(
            child: TodayClassesStrip(
              entries: todayEntries(items, now),
              onTap: (e) => context.push(
                  '/classes/${e.gymClass.id}/sessions/${e.session.id}'),
            ),
          ),
          classes.when(
            loading: () => const SliverFillRemaining(
                child: Center(child: CupertinoActivityIndicator())),
            error: (_, __) => const SliverFillRemaining(
                child: Center(child: Text('خطا در دریافت کلاس‌ها'))),
            data: (_) => SliverToBoxAdapter(
              child: CupertinoListSection.insetGrouped(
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
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${toPersianDigits('${c.sessions.length}')} جلسه · '
                            '${toPersianDigits('${c.coachIds.length}')} مربی',
                            style: AppText.caption(context),
                          ),
                          const SizedBox(height: AppSpacing.s1),
                          if (todayEntries([c], now).isEmpty)
                            Text('امروز جلسه‌ای ندارد',
                                style: AppText.caption(context))
                          else
                            AttendanceChip(
                              classId: c.id,
                              sessionId: todayEntries([c], now).first.session.id,
                            ),
                        ],
                      ),
                      trailing: const CupertinoListTileChevron(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
