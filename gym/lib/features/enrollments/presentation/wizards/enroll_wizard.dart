import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../../classes/domain/gym_class.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/enrollment.dart';
import '../providers/enrollments_providers.dart';

enum _EnrollStep { athlete, clazz, confirm }

/// فرایند ثبت‌نام ورزشکار. اگر [classId] داده شود، مرحله‌ی انتخاب کلاس حذف می‌شود.
class EnrollWizard extends ConsumerStatefulWidget {
  const EnrollWizard({super.key, this.classId});

  final String? classId;

  @override
  ConsumerState<EnrollWizard> createState() => _EnrollWizardState();
}

class _EnrollWizardState extends ConsumerState<EnrollWizard> {
  late final List<_EnrollStep> _steps;
  int _step = 0;
  String _query = '';
  UserId? _athleteId;
  String? _classId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _classId = widget.classId;
    _steps = [
      _EnrollStep.athlete,
      if (widget.classId == null) _EnrollStep.clazz,
      _EnrollStep.confirm,
    ];
  }

  Future<void> _next() async {
    final current = _steps[_step];
    if (current == _EnrollStep.athlete && _athleteId == null) {
      await showAppMessage(context, 'ابتدا ورزشکار را انتخاب کنید.');
      return;
    }
    if (current == _EnrollStep.clazz && _classId == null) {
      await showAppMessage(context, 'ابتدا کلاس را انتخاب کنید.');
      return;
    }
    if (current != _EnrollStep.confirm) {
      setState(() {
        _step++;
        _query = '';
      });
      return;
    }
    await _submit();
  }

  Future<void> _submit() async {
    final classId = _classId;
    final athleteId = _athleteId;
    if (classId == null || athleteId == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(enrollmentsRepositoryProvider).enroll(
            gymId: ref.read(currentGymIdProvider),
            classId: classId,
            athleteId: athleteId,
          );
      ref.invalidate(classEnrollmentsProvider(classId));
      ref.invalidate(classEnrollmentCountProvider(classId));
      if (mounted) Navigator.of(context).pop(true);
    } on EnrollmentsException catch (e) {
      if (mounted) await showAppMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final athletes = ref.watch(athletesProvider).valueOrNull ?? const <PersonRecord>[];
    final classes = ref.watch(classesProvider).valueOrNull ?? const <GymClass>[];
    final current = _steps[_step];
    final isLast = current == _EnrollStep.confirm;
    return WizardChrome(
      title: 'ثبت‌نام ورزشکار',
      step: _step,
      total: _steps.length,
      nextLabel: isLast ? 'ثبت‌نام' : 'بعدی',
      onNext: _saving ? null : () => _next(),
      onBack: _step == 0
          ? null
          : () => setState(() {
                _step--;
                _query = '';
              }),
      busy: _saving,
      child: switch (current) {
        _EnrollStep.athlete => _athleteStep(athletes),
        _EnrollStep.clazz => _classStep(classes),
        _EnrollStep.confirm => _confirmStep(athletes, classes),
      },
    );
  }

  Widget _athleteStep(List<PersonRecord> all) {
    final c = AppColors.of(context);
    final list = all
        .where((p) =>
            p.user.status == UserStatus.active &&
            p.user.fullName.contains(_query))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: CupertinoSearchTextField(
            placeholder: 'جستجوی ورزشکار',
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('ورزشکاران فعال'),
          children: list.isEmpty
              ? [
                  CupertinoListTile(
                    title: Text('ورزشکار فعالی یافت نشد.',
                        style: AppText.caption(context)),
                  ),
                ]
              : [
                  for (final p in list)
                    CupertinoListTile(
                      title: Text(p.user.fullName),
                      onTap: () => setState(() => _athleteId = p.user.id),
                      trailing: _athleteId == p.user.id
                          ? Icon(CupertinoIcons.check_mark, color: c.accent)
                          : null,
                    ),
                ],
        ),
      ],
    );
  }

  Widget _classStep(List<GymClass> classes) {
    final c = AppColors.of(context);
    final now = DateTime.now();
    final list = classes.where((g) => !g.isCompletedAt(now)).toList();
    return CupertinoListSection.insetGrouped(
      header: const Text('کلاس موردنظر'),
      children: list.isEmpty
          ? [
              CupertinoListTile(
                title: Text('کلاس فعالی وجود ندارد.',
                    style: AppText.caption(context)),
              ),
            ]
          : [
              for (final g in list)
                CupertinoListTile(
                  title: Text(g.title),
                  subtitle: Text(
                    'ظرفیت ${toPersianDigits('${g.capacity}')} نفر',
                    style: AppText.caption(context),
                  ),
                  onTap: () => setState(() => _classId = g.id),
                  trailing: _classId == g.id
                      ? Icon(CupertinoIcons.check_mark, color: c.accent)
                      : null,
                ),
            ],
    );
  }

  Widget _confirmStep(List<PersonRecord> athletes, List<GymClass> classes) {
    PersonRecord? athlete;
    for (final p in athletes) {
      if (p.user.id == _athleteId) athlete = p;
    }
    GymClass? gymClass;
    for (final g in classes) {
      if (g.id == _classId) gymClass = g;
    }
    return CupertinoListSection.insetGrouped(
      header: const Text('بررسی و تأیید'),
      footer: const Text('پس از ثبت، ورزشکار در ظرفیت کلاس قرار می‌گیرد.'),
      children: [
        InfoRow(label: 'ورزشکار', value: athlete?.user.fullName ?? '—'),
        InfoRow(label: 'کلاس', value: gymClass?.title ?? '—'),
        InfoRow(
          label: 'شهریه',
          value: gymClass == null ? '—' : formatToman(gymClass.priceToman),
        ),
      ],
    );
  }
}
