import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/jalali_date_field.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../../../core/date/jalali.dart';
import '../../domain/models/athlete_profile.dart';
import '../../domain/models/coach_profile.dart';
import '../../domain/models/person_draft.dart';
import '../../domain/models/person_kind.dart';
import '../../domain/models/person_record.dart';
import '../../domain/models/staff_profile.dart';
import '../../domain/repositories/users_repository.dart';
import '../../domain/validators/user_validators.dart';
import '../providers/users_feed_controller.dart';
import '../providers/users_providers.dart';

enum _UserStep { kind, identity, details, review }

/// فرایند چندمرحله‌ای افزودن یا ویرایش کاربر. با پایان موفق، true برمی‌گرداند.
class UserWizard extends ConsumerStatefulWidget {
  const UserWizard({super.key, this.initialKind, this.editing})
      : assert(initialKind != null || editing != null);

  final PersonKind? initialKind;
  final PersonRecord? editing;

  @override
  ConsumerState<UserWizard> createState() => _UserWizardState();
}

class _UserWizardState extends ConsumerState<UserWizard> {
  late PersonKind _kind;
  late final List<_UserStep> _steps;
  int _step = 0;
  bool _saving = false;

  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _job;
  late final TextEditingController _salary;
  late final TextEditingController _hours;
  late final TextEditingController _specialties;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _goal;
  late final List<TextEditingController> _all;

  Gender? _gender;
  DateTime? _birth;
  UserStatus _status = UserStatus.active;
  StaffRole _staffRole = StaffRole.receptionist;

  bool get _isEdit => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final r = widget.editing;
    final u = r?.user;
    final p = r?.profile;

    _kind = r?.kind ?? widget.initialKind!;
    _steps = [
      if (!_isEdit) _UserStep.kind,
      _UserStep.identity,
      _UserStep.details,
      _UserStep.review,
    ];

    _gender = u?.gender;
    _birth = u?.birthDate;
    _status = u?.status ?? UserStatus.active;

    _name = TextEditingController(text: u?.fullName ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _email = TextEditingController(text: u?.email ?? '');
    _job = TextEditingController(
        text: p is StaffProfile ? p.jobDescription : '');
    _salary = TextEditingController(
        text: p is StaffProfile ? '${p.monthlySalary}' : '');
    _hours = TextEditingController(
        text: p is StaffProfile ? '${p.weeklyHours}' : '');
    _staffRole = p is StaffProfile ? p.role : StaffRole.receptionist;
    _specialties = TextEditingController(
        text: p is CoachProfile ? p.specialties.join('، ') : '');
    _height = TextEditingController(
        text: p is AthleteProfile ? '${p.heightCm}' : '');
    _weight = TextEditingController(
        text: p is AthleteProfile ? '${p.weightKg}' : '');
    _goal = TextEditingController(text: p is AthleteProfile ? p.goal : '');

    _all = [
      _name,
      _phone,
      _email,
      _job,
      _salary,
      _hours,
      _specialties,
      _height,
      _weight,
      _goal,
    ];
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  String get _kindHeader => switch (_kind) {
        PersonKind.staff => 'اطلاعات کاری',
        PersonKind.coach => 'تخصص',
        PersonKind.athlete => 'اطلاعات ورزشی',
      };

  String _titleOf(_UserStep s) => switch (s) {
        _UserStep.kind => 'نوع کاربر',
        _UserStep.identity => 'مشخصات هویتی',
        _UserStep.details => _kindHeader,
        _UserStep.review => 'بررسی و ثبت',
      };

  String? _validateStep(_UserStep s) => switch (s) {
        _UserStep.kind => null,
        _UserStep.identity => UserValidators.fullName(_name.text) ??
            UserValidators.phone(_phone.text) ??
            UserValidators.email(_email.text),
        _UserStep.details => switch (_kind) {
            PersonKind.staff =>
              UserValidators.number(_salary.text, label: 'حقوق ماهانه') ??
                  UserValidators.number(_hours.text, label: 'ساعت کار'),
            PersonKind.coach => null,
            PersonKind.athlete =>
              UserValidators.number(_height.text, label: 'قد', min: 50) ??
                  UserValidators.number(_weight.text, label: 'وزن', min: 20),
          },
        _UserStep.review => null,
      };

  Future<void> _next() async {
    final current = _steps[_step];
    final error = _validateStep(current);
    if (error != null) {
      await showAppMessage(context, error);
      return;
    }
    if (_step < _steps.length - 1) {
      setState(() => _step++);
      return;
    }
    await _save();
  }

  int _int(String s) => int.tryParse(toEnglishDigits(s).trim()) ?? 0;

  PersonDraft _buildDraft() => PersonDraft(
        kind: _kind,
        fullName: _name.text.trim(),
        phone: UserValidators.normalizePhone(_phone.text),
        email: _email.text,
        gender: _gender,
        birthDate: _birth,
        status: _status,
        staffRole: _staffRole,
        jobDescription: _job.text.trim(),
        monthlySalary: _int(_salary.text),
        weeklyHours: _int(_hours.text),
        specialties: _specialties.text
            .split('،')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        heightCm: _int(_height.text),
        weightKg: _int(_weight.text),
        goal: _goal.text.trim(),
      );

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final repo = ref.read(usersRepositoryProvider);
      final gymId = ref.read(currentGymIdProvider);
      final draft = _buildDraft();
      final PersonRecord saved = widget.editing == null
          ? await repo.create(gymId: gymId, draft: draft)
          : await repo.update(
              gymId: gymId,
              id: widget.editing!.user.id,
              draft: draft,
            );

      for (final k in PersonKind.values) {
        ref.invalidate(usersFeedProvider(k));
      }
      ref.invalidate(coachesProvider);
      ref.invalidate(athletesProvider);
      ref.invalidate(userDetailProvider(saved.user.id));

      if (mounted) Navigator.of(context).pop(true);
    } on UsersException catch (e) {
      if (mounted) await showAppMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _steps[_step];
    final isLast = _step == _steps.length - 1;
    return WizardChrome(
      title: _isEdit ? 'ویرایش کاربر' : 'افزودن ${_kind.label}',
      step: _step,
      total: _steps.length,
      nextLabel: isLast ? (_isEdit ? 'ذخیره تغییرات' : 'ثبت کاربر') : 'بعدی',
      onNext: _saving ? null : () => _next(),
      onBack: _step == 0 ? null : () => setState(() => _step--),
      busy: _saving,
      child: _stepBody(current),
    );
  }

  Widget _stepBody(_UserStep s) => switch (s) {
        _UserStep.kind => _kindStep(),
        _UserStep.identity => _identityStep(),
        _UserStep.details => _detailsStep(),
        _UserStep.review => _reviewStep(),
      };

  Widget _kindStep() => CupertinoFormSection.insetGrouped(
        header: Text(_titleOf(_UserStep.kind)),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: CupertinoSlidingSegmentedControl<PersonKind>(
              groupValue: _kind,
              onValueChanged: (v) {
                if (v != null) setState(() => _kind = v);
              },
              children: {
                for (final k in PersonKind.values)
                  k: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(k.label),
                  ),
              },
            ),
          ),
        ],
      );

  Widget _identityStep() => CupertinoFormSection.insetGrouped(
        header: Text(_titleOf(_UserStep.identity)),
        children: [
          _field('نام و نام خانوادگی', _name),
          _field('موبایل', _phone, type: TextInputType.phone, placeholder: '09…'),
          _field('ایمیل', _email, type: TextInputType.emailAddress),
          CupertinoFormRow(
            prefix: const Text('جنسیت'),
            child: CupertinoSlidingSegmentedControl<Gender>(
              groupValue: _gender,
              onValueChanged: (v) => setState(() => _gender = v),
              children: {
                for (final g in Gender.values)
                  g: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(g.label),
                  ),
              },
            ),
          ),
          JalaliDateField(
            label: 'تاریخ تولد',
            value: _birth,
            onChanged: (d) => setState(() => _birth = d),
          ),
          if (_isEdit)
            CupertinoFormRow(
              prefix: const Text('وضعیت'),
              child: CupertinoSlidingSegmentedControl<UserStatus>(
                groupValue: _status,
                onValueChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
                children: {
                  for (final s in UserStatus.values)
                    s: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(s.label),
                    ),
                },
              ),
            ),
        ],
      );

  Widget _detailsStep() => CupertinoFormSection.insetGrouped(
        header: Text(_titleOf(_UserStep.details)),
        children: _kindFields(),
      );

  List<Widget> _kindFields() => switch (_kind) {
        PersonKind.staff => [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s3),
              child: CupertinoSlidingSegmentedControl<StaffRole>(
                groupValue: _staffRole,
                onValueChanged: (v) {
                  if (v != null) setState(() => _staffRole = v);
                },
                children: {
                  for (final r in StaffRole.values)
                    r: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(r.label),
                    ),
                },
              ),
            ),
            _field('شرح وظیفه', _job),
            _field('حقوق ماهانه', _salary,
                type: TextInputType.number, placeholder: 'به تومان'),
            _field('ساعت کار هفتگی', _hours, type: TextInputType.number),
          ],
        PersonKind.coach => [
            _field('تخصص‌ها', _specialties, placeholder: 'با «،» جدا کنید'),
          ],
        PersonKind.athlete => [
            _field('قد (سانتی‌متر)', _height, type: TextInputType.number),
            _field('وزن (کیلوگرم)', _weight, type: TextInputType.number),
            _field('هدف تمرینی', _goal),
          ],
      };

  Widget _reviewStep() {
    final kindRows = switch (_kind) {
      PersonKind.staff => [
          InfoRow(label: 'سمت', value: _staffRole.label),
          InfoRow(label: 'شرح وظیفه', value: _job.text.trim()),
          InfoRow(
              label: 'حقوق ماهانه',
              value: formatToman(_int(_salary.text))),
          InfoRow(
              label: 'ساعت کار هفتگی',
              value: '${toPersianDigits('${_int(_hours.text)}')} ساعت'),
        ],
      PersonKind.coach => [
          InfoRow(label: 'تخصص‌ها', value: _specialties.text.trim()),
        ],
      PersonKind.athlete => [
          InfoRow(
              label: 'قد',
              value: '${toPersianDigits('${_int(_height.text)}')} سانتی‌متر'),
          InfoRow(
              label: 'وزن',
              value: '${toPersianDigits('${_int(_weight.text)}')} کیلوگرم'),
          InfoRow(label: 'هدف تمرینی', value: _goal.text.trim()),
        ],
    };
    return Column(
      children: [
        CupertinoListSection.insetGrouped(
          header: const Text('مشخصات هویتی'),
          children: [
            InfoRow(label: 'نام', value: _name.text.trim()),
            InfoRow(label: 'موبایل', value: toPersianDigits(_phone.text.trim())),
            InfoRow(label: 'ایمیل', value: _email.text.trim().isEmpty ? '—' : _email.text.trim()),
            InfoRow(label: 'جنسیت', value: _gender?.label ?? '—'),
            InfoRow(
                label: 'تاریخ تولد',
                value: _birth == null ? '—' : formatJalaliLong(_birth!)),
            if (_isEdit) InfoRow(label: 'وضعیت', value: _status.label),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: Text('نقش · ${_kind.label}'),
          children: kindRows,
        ),
      ],
    );
  }

  CupertinoTextFormFieldRow _field(
    String label,
    TextEditingController c, {
    TextInputType? type,
    String? placeholder,
  }) =>
      CupertinoTextFormFieldRow(
        prefix: Text(label),
        controller: c,
        keyboardType: type,
        placeholder: placeholder,
      );
}
