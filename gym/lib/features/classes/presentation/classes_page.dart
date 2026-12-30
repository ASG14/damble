import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/user/user.dart';
import '../../../core/session/session.dart';
import '../../../core/utils/format.dart';
import '../../users/domain/models/person_record.dart';
import '../../users/presentation/providers/users_providers.dart';
import '../data/mock_classes_repository.dart';
import '../domain/gym_class.dart';

final classesRepositoryProvider =
    Provider<ClassesRepository>((ref) => MockClassesRepository());

final classesProvider = FutureProvider<List<GymClass>>((ref) => ref
    .watch(classesRepositoryProvider)
    .listClasses(ref.watch(currentGymIdProvider)));

class ClassesPage extends ConsumerWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final coaches = ref.watch(coachesProvider);

    String coachName(UserId id) {
      final list = coaches.valueOrNull ?? const <PersonRecord>[];
      for (final r in list) {
        if (r.user.id == id) return r.user.fullName;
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
              onPressed: () => showCupertinoDialog<void>(
                context: context,
                builder: (ctx) => CupertinoAlertDialog(
                  content:
                      const Text('فرم افزودن کلاس در نسخه‌ی بعد اضافه می‌شود.'),
                  actions: [
                    CupertinoDialogAction(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('باشه'),
                    ),
                  ],
                ),
              ),
              child: const Icon(CupertinoIcons.add),
            ),
          ),
          ...classes.when(
            loading: () => const <Widget>[
              SliverFillRemaining(
                  child: Center(child: CupertinoActivityIndicator())),
            ],
            error: (_, __) => const <Widget>[
              SliverFillRemaining(
                  child: Center(child: Text('خطا در بارگذاری اطلاعات'))),
            ],
            data: (list) => <Widget>[
              SliverToBoxAdapter(
                child: CupertinoListSection.insetGrouped(
                  children: [
                    for (final c in list)
                      CupertinoListTile(
                        title: Text(c.title),
                        subtitle: Text(
                          '${c.description}\n'
                          'مربی: ${coachName(c.coachId)} · ${c.weekday} ${toPersianDigits(c.startTime)}',
                        ),
                        additionalInfo: Text(formatToman(c.priceToman)),
                        trailing: Text(
                          '${toPersianDigits('${c.enrolled}')}/${toPersianDigits('${c.capacity}')}',
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
