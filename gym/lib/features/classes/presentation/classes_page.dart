import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/utils/format.dart';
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
        child: CustomScrollView(slivers: [
      CupertinoSliverNavigationBar(
          largeTitle: const Text('دوره‌ها و کلاس‌ها'),
          trailing: CupertinoButton(
              color: AppColors.blue3,
              borderRadius: BorderRadius.circular(10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              onPressed: () => context.push('/classes/new'),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(CupertinoIcons.add, size: 16, color: AppColors.neutral1),
                SizedBox(width: 5),
                Text('افزودن کلاس', style: TextStyle(color: AppColors.neutral1))
              ]))),
      data.when(
          loading: () => const SliverFillRemaining(
              child: Center(child: CupertinoActivityIndicator())),
          error: (_, __) => SliverFillRemaining(
              child: Center(
                  child: CupertinoButton(
                      onPressed: () => ref.invalidate(classesProvider),
                      child: const Text('بارگذاری مجدد')))),
          data: (items) {
            final active = items.where((c) => !c.isCompletedAt(now)).toList()
              ..sort((a, b) => (a.endsAt ?? DateTime(1900))
                  .compareTo(b.endsAt ?? DateTime(1900)));
            final archived = items.where((c) => c.isCompletedAt(now)).toList()
              ..sort((a, b) => (b.endsAt ?? DateTime(1900))
                  .compareTo(a.endsAt ?? DateTime(1900)));
            return SliverList(
                delegate: SliverChildListDelegate([
              if (active.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('کلاس فعالی ثبت نشده است.')),
              for (final c in active) _tile(context, c),
              if (archived.isNotEmpty) ...[
                const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('آرشیو کلاس‌های پایان‌یافته',
                        style: AppText.heading)),
                for (final c in archived) _tile(context, c)
              ]
            ]));
          })
    ]));
  }

  Widget _tile(BuildContext context, GymClass c) => CupertinoListTile(
      onTap: () => context.push('/classes/${c.id}'),
      title: Text(c.title),
      subtitle: Text(
          '${c.sessions.length} جلسه · ${c.coachIds.length} مربی · ظرفیت ${toPersianDigits('${c.capacity}')} نفر'),
      additionalInfo: Text(formatToman(c.priceToman)),
      trailing: const Icon(CupertinoIcons.chevron_left));
}
