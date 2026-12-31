import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/item_picker.dart';
import '../../../classes/domain/gym_class.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/enrollment.dart';
import '../providers/enrollments_providers.dart';

/// ردیف افقی ثبت‌نام سریع: یک ورزشکار را به یک کلاس اضافه می‌کند.
class QuickEnrollBar extends ConsumerStatefulWidget {
  const QuickEnrollBar({super.key});

  @override
  ConsumerState<QuickEnrollBar> createState() => _QuickEnrollBarState();
}

class _QuickEnrollBarState extends ConsumerState<QuickEnrollBar> {
  PersonRecord? _athlete;
  GymClass? _gymClass;
  bool _busy = false;

  Future<void> _pickAthlete(List<PersonRecord> athletes) async {
    if (athletes.isEmpty) {
      await showAppMessage(context, 'ورزشکار فعالی برای انتخاب وجود ندارد.');
      return;
    }
    final picked = await showItemPicker<PersonRecord>(
      context,
      title: 'انتخاب ورزشکار',
      items: athletes,
      labelOf: (p) => p.user.fullName,
    );
    if (picked != null) setState(() => _athlete = picked);
  }

  Future<void> _pickClass(List<GymClass> classes) async {
    if (classes.isEmpty) {
      await showAppMessage(context, 'کلاس فعالی برای انتخاب وجود ندارد.');
      return;
    }
    final picked = await showItemPicker<GymClass>(
      context,
      title: 'انتخاب کلاس',
      items: classes,
      labelOf: (g) => g.title,
    );
    if (picked != null) setState(() => _gymClass = picked);
  }

  Future<void> _submit() async {
    final athlete = _athlete;
    final gymClass = _gymClass;
    if (athlete == null || gymClass == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(enrollmentsRepositoryProvider).enroll(
            gymId: ref.read(currentGymIdProvider),
            classId: gymClass.id,
            athleteId: athlete.user.id,
          );
      ref.invalidate(classEnrollmentsProvider(gymClass.id));
      ref.invalidate(classEnrollmentCountProvider(gymClass.id));
      if (!mounted) return;
      setState(() {
        _athlete = null;
        _gymClass = null;
      });
      await showAppMessage(
          context, '${athlete.user.fullName} در ${gymClass.title} ثبت‌نام شد.');
    } on EnrollmentsException catch (e) {
      if (mounted) await showAppMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final now = DateTime.now();
    final athletes = (ref.watch(athletesProvider).valueOrNull ?? const <PersonRecord>[])
        .where((p) => p.user.status == UserStatus.active)
        .toList();
    final classes = (ref.watch(classesProvider).valueOrNull ?? const <GymClass>[])
        .where((g) => !g.isCompletedAt(now))
        .toList();
    final ready = _athlete != null && _gymClass != null && !_busy;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s2),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          children: [
            Expanded(
              child: _QuickField(
                label: 'ورزشکار',
                value: _athlete?.user.fullName,
                onTap: () => _pickAthlete(athletes),
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: _QuickField(
                label: 'کلاس',
                value: _gymClass?.title,
                onTap: () => _pickClass(classes),
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 44),
              color: ready ? c.accent : c.fill,
              borderRadius: BorderRadius.circular(AppRadius.control),
              onPressed: ready ? _submit : null,
              child: Icon(CupertinoIcons.add,
                  color: ready ? c.onAccent : c.secondaryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickField extends StatelessWidget {
  const _QuickField({required this.label, required this.value, required this.onTap});

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppText.caption(context)),
            Text(
              value ?? 'انتخاب کنید',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body.copyWith(
                fontSize: 14,
                color: value == null ? c.secondaryLabel : c.label,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
