import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../classes/presentation/providers/classes_providers.dart';

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final now =
        ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
    return CupertinoPageScaffold(
        child: CustomScrollView(slivers: [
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
            return SliverList(
                delegate: SliverChildListDelegate([
              if (active.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('کلاس فعالی وجود ندارد.')),
              for (final c in active)
                CupertinoListTile(
                    onTap: () => context.push('/attendance/${c.id}'),
                    title: Text(c.title),
                    subtitle: Text(
                        '${c.sessions.length} جلسه · ${c.coachIds.length} مربی'),
                    trailing: const Icon(CupertinoIcons.chevron_left)),
              if (archived.isNotEmpty) ...[
                const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('آرشیو کلاس‌های پایان‌یافته',
                        style: AppText.heading)),
                for (final c in archived)
                  CupertinoListTile(
                      onTap: () => context.push('/attendance/${c.id}'),
                      title: Text(c.title),
                      subtitle: const Text('پایان‌یافته'),
                      trailing: const Icon(CupertinoIcons.chevron_left))
              ]
            ]));
          })
    ]));
  }
}
