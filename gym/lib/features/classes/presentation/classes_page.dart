import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/wizard_chrome.dart';
import '../../enrollments/presentation/widgets/quick_enroll_bar.dart';
import '../domain/gym_class.dart';
import 'providers/classes_providers.dart';
import 'widgets/class_widgets.dart';
import 'wizards/class_wizard.dart';

class ClassesPage extends ConsumerStatefulWidget {
  const ClassesPage({super.key});

  @override
  ConsumerState<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends ConsumerState<ClassesPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(classesProvider);
    final now =
        ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
    final items = data.valueOrNull ?? const <GymClass>[];

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('دوره‌ها و کلاس‌ها'),
            leading: appMenuLeading(context),
          ),
          SliverToBoxAdapter(
            child: TodayClassesStrip(
              entries: todayEntries(items, now),
              onTap: (e) => context.push(
                  '/classes/${e.gymClass.id}/sessions/${e.session.id}'),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: CupertinoSearchTextField(
                placeholder: 'جستجوی کلاس',
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: QuickEnrollBar()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: AppPrimaryButton(
                label: 'افزودن کلاس',
                icon: CupertinoIcons.add,
                onPressed: () =>
                    showWizardSheet<bool>(context, builder: (_) => const ClassWizard()),
              ),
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
            data: (all) {
              final filtered = all
                  .where((c) => c.title.contains(_query))
                  .toList();
              final active = filtered.where((c) => !c.isCompletedAt(now)).toList()
                ..sort((a, b) => (a.endsAt ?? DateTime(1900))
                    .compareTo(b.endsAt ?? DateTime(1900)));
              final archived = filtered.where((c) => c.isCompletedAt(now)).toList()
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
                                  'کلاس فعالی یافت نشد.',
                                  style: AppText.caption(context),
                                ),
                              ),
                            ]
                          : [for (final c in active) _tile(context, c, now)],
                    ),
                    if (archived.isNotEmpty)
                      CupertinoListSection.insetGrouped(
                        header: const Text('آرشیو کلاس‌های پایان‌یافته'),
                        children: [
                          for (final c in archived) _tile(context, c, now),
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

  Widget _tile(BuildContext context, GymClass c, DateTime now) {
    final todays = todayEntries([c], now);
    return CupertinoListTile(
      onTap: () => context.push('/classes/${c.id}'),
      title: Text(c.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(classDateRange(c),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption(context)),
          Text(
            '${toPersianDigits('${c.sessions.length}')} جلسه · '
            '${toPersianDigits('${c.coachIds.length}')} مربی · '
            'ظرفیت ${toPersianDigits('${c.capacity}')} نفر',
            style: AppText.caption(context),
          ),
          const SizedBox(height: AppSpacing.s1),
          if (todays.isEmpty)
            Text('امروز جلسه‌ای ندارد', style: AppText.caption(context))
          else
            AttendanceChip(
              classId: c.id,
              sessionId: todays.first.session.id,
            ),
        ],
      ),
      additionalInfo: Text(formatToman(c.priceToman), style: AppText.body),
      trailing: const CupertinoListTileChevron(),
    );
  }
}
