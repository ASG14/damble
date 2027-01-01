import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/navigation/app_top_bar.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/wizard_chrome.dart';
import '../../enrollments/presentation/widgets/quick_enroll_bar.dart';
import '../domain/gym_class.dart';
import 'providers/classes_providers.dart';
import 'widgets/class_widgets.dart';
import 'wizards/class_wizard.dart';

enum _ClassesTab { classes, attendance }

/// صفحه‌ی کلاس‌ها با دو تب: فهرست کلاس‌ها و حضور و غیاب.
class ClassesPage extends ConsumerStatefulWidget {
  const ClassesPage({super.key});

  @override
  ConsumerState<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends ConsumerState<ClassesPage> {
  String _query = '';
  _ClassesTab _tab = _ClassesTab.classes;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(classesProvider);
    final now =
        ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
    final items = data.valueOrNull ?? const <GymClass>[];

    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'کلاس‌ها'),
      child: CustomScrollView(
        slivers: [
          SliverPadding(padding: EdgeInsets.only(top: navBarInset(context))),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: CupertinoSlidingSegmentedControl<_ClassesTab>(
                groupValue: _tab,
                onValueChanged: (v) {
                  if (v != null) setState(() => _tab = v);
                },
                children: const {
                  _ClassesTab.classes: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('فهرست کلاس‌ها'),
                  ),
                  _ClassesTab.attendance: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('حضور و غیاب'),
                  ),
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: TodayClassesStrip(
              entries: todayEntries(items, now),
              onTap: (e) => context.push(
                  '/classes/${e.gymClass.id}/sessions/${e.session.id}'),
            ),
          ),
          if (_tab == _ClassesTab.classes)
            ..._classesSlivers(data, items, now)
          else
            ..._attendanceSlivers(data, items, now),
        ],
      ),
    );
  }

  List<GymClass> _active(List<GymClass> items, DateTime now) =>
      items.where((c) => !c.isCompletedAt(now)).toList()
        ..sort((a, b) => (a.endsAt ?? DateTime(1900))
            .compareTo(b.endsAt ?? DateTime(1900)));

  List<Widget> _classesSlivers(
    AsyncValue<List<GymClass>> data,
    List<GymClass> items,
    DateTime now,
  ) {
    return [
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
            onPressed: () => showWizardSheet<bool>(
              context,
              builder: (_) => const ClassWizard(),
            ),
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
        data: (_) {
          final filtered = items.where((c) => c.title.contains(_query)).toList();
          final active = _active(filtered, now);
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
                            title: Text('کلاس فعالی یافت نشد.',
                                style: AppText.caption(context)),
                          ),
                        ]
                      : [for (final c in active) _classTile(c, now)],
                ),
                if (archived.isNotEmpty)
                  CupertinoListSection.insetGrouped(
                    header: const Text('آرشیو کلاس‌های پایان‌یافته'),
                    children: [for (final c in archived) _classTile(c, now)],
                  ),
              ],
            ),
          );
        },
      ),
    ];
  }

  List<Widget> _attendanceSlivers(
    AsyncValue<List<GymClass>> data,
    List<GymClass> items,
    DateTime now,
  ) {
    final active = _active(items, now);
    return [
      data.when(
        loading: () => const SliverFillRemaining(
            child: Center(child: CupertinoActivityIndicator())),
        error: (_, __) => const SliverFillRemaining(
            child: Center(child: Text('خطا در دریافت کلاس‌ها'))),
        data: (_) => SliverToBoxAdapter(
          child: CupertinoListSection.insetGrouped(
            header: const Text('کلاس‌های فعال'),
            footer: Text(active.isEmpty
                ? 'کلاس فعالی وجود ندارد.'
                : 'برای ثبت حضور، کلاس را باز کرده و جلسه‌ی موردنظر را انتخاب کنید.'),
            children: [
              for (final c in active)
                CupertinoListTile(
                  onTap: () => context.push('/classes/${c.id}'),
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
    ];
  }

  Widget _classTile(GymClass c, DateTime now) {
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
