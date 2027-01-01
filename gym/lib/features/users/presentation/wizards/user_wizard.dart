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
import '../../domain/models/athlete_info.dart';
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
import '../widgets/job_title_section.dart';

enum _UserStep { kind, identity, athlete, job, review }

/// فرایند چندمرحله‌ای افزودن یا ویرایش کاربر. با پایان موفق، true برمی‌گرداند.
///
/// مراحل بر اساس نقش تعیین می‌شوند:
/// ورزشکار: هویت، ورزشی، بررسی — مربی: هویت، ورزشی، شغلی، بررسی — نیروی خدماتی: هویت، شغلی، بررسی.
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
  int _step = 0;
  bool _saving = false;

  // اطلاعات کاربری
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _nationalCode;
  late final TextEditingController _province;
  late final TextEditingController _city;
  late final TextEditingController _address;
  Gender? _gender;
  DateTime? _birth;
  UserStatus _status = UserStatus.active;

  // اطلاعات ورزشی
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _illnessNote;
  late final TextEditingController _surgeryNote;
  bool _hasIllness = false;
  bool _hasSurgery = false;
  SportsInsuranceStatus _insurance = SportsInsuranceStatus.notChecked;
  final Set<String> _disciplines = {};

  // اطلاعات شغلی
  String _jobTitle = '';
  late final TextEditingController _history;
  late final TextEditingController _educationDocs;
  late final TextEditingController _professionalDocs;
  late final TextEditingController _fixedIncome;
  late final TextEditingController _commission;

  late final List<TextEditingController> _all;

  bool get _isEdit => widget.editing != null;

  List<_UserStep> get _steps => [
        if (!_isEdit) _UserStep.kind,
        _UserStep.identity,
        if (_kind != PersonKind.staff) _UserStep.athlete,
        if (_kind != PersonKind.athlete) _UserStep.job,
        _UserStep.review,
      ];

  @override
  void initState() {
    super.initState();
    final r = widget.editing;
    final u = r?.user;
    final p = r?.profile;
    _kind = r?.kind ?? widget.initialKind!;

    final athlete = switch (p) {
      AthleteProfile a => a.info,
      CoachProfile c => c.athlete,
      _ => null,
    };
    final job = switch (p) {
      StaffProfile s => s.job,
      CoachProfile c => c.job,
      _ => null,
    };

    _name = TextEditingController(text: u?.fullName ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _email = TextEditingController(text: u?.email ?? '');
    _nationalCode = TextEditingController(text: u?.nationalCode ?? '');
    _province = TextEditingController(text: u?.province ?? '');
    _city = TextEditingController(text: u?.city ?? '');
    _address = TextEditingController(text: u?.address ?? '');
    _gender = u?.gender;
    _birth = u?.birthDate;
    _status = u?.status ?? UserStatus.active;

    _height = TextEditingController(text: athlete == null ? '' : '${athlete.heightCm}');
    _weight = TextEditingController(text: athlete == null ? '' : '${athlete.weightKg}');
    _illnessNote = TextEditingController(text: athlete?.illnessNote ?? '');
    _surgeryNote = TextEditingController(text: athlete?.surgeryNote ?? '');
    _hasIllness = athlete?.hasIllness ?? false;
    _hasSurgery = athlete?.hasSurgery ?? false;
    _insurance = athlete?.insurance ?? SportsInsuranceStatus.notChecked;
    _disciplines.addAll(athlete?.disciplines ?? const []);

    _jobTitle = p is StaffProfile ? p.jobTitle : '';
    _history = TextEditingController(text: job?.professionalHistory ?? '');
    _educationDocs = TextEditingController(text: job?.educationDocs.join('، ') ?? '');
    _professionalDocs = TextEditingController(text: job?.professionalDocs.join('، ') ?? '');
    _fixedIncome = TextEditingController(text: job == null ? '' : '${job.fixedIncome}');
    _commission = TextEditingController(text: job == null ? '' : '${job.commissionPercent}');

    _all = [
      _name, _phone, _email, _nationalCode, _province, _city, _address,
      _height, _weight, _illnessNote, _surgeryNote,
      _history, _educationDocs, _professionalDocs, _fixedIncome, _commission,
    ];
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  String _titleOf(_UserStep s) => switch (s) {
        _UserStep.kind => 'نوع کاربر',
        _UserStep.identity => 'اطلاعات کاربری',
        _UserStep.athlete => 'اطلاعات ورزشی',
        _UserStep.job => 'اطلاعات شغلی',
        _UserStep.review => 'بررسی و ثبت',
      };

  String? _validateStep(_UserStep s) {
    switch (s) {
      case _UserStep.kind:
        return null;
      case _UserStep.identity:
        return UserValidators.fullName(_name.text) ??
            UserValidators.phone(_phone.text) ??
            UserValidators.nationalCode(_nationalCode.text) ??
            UserValidators.email(_email.text);
      case _UserStep.athlete:
        final err = UserValidators.number(_height.text,
                label: 'قد', required: true, min: 50, max: 260) ??
            UserValidators.number(_weight.text,
                label: 'وزن', required: true, min: 20, max: 400);
        if (err != null) return err;
        if (_hasIllness && _illnessNote.text.trim().isEmpty) {
          return 'توضیح سابقه‌ی بیماری را وارد کنید.';
        }
        if (_hasSurgery && _surgeryNote.text.trim().isEmpty) {
          return 'توضیح سابقه‌ی جراحی را وارد کنید.';
        }
        return null;
      case _UserStep.job:
        if (_kind == PersonKind.staff && _jobTitle.isEmpty) {
          return 'عنوان شغلی را انتخاب کنید.';
        }
        return UserValidators.number(_fixedIncome.text,
                label: 'درآمد ثابت') ??
            UserValidators.number(_commission.text,
                label: 'درصد کمیسیون', min: 0, max: 100);
      case _UserStep.review:
        return null;
    }
  }

  Future<void> _next() async {
    final error = _validateStep(_steps[_step]);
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

  List<String> _split(String s) => s
      .split('،')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  PersonDraft _buildDraft() => PersonDraft(
        kind: _kind,
        fullName: _name.text.trim(),
        phone: UserValidators.normalizePhone(_phone.text),
        email: _email.text,
        gender: _gender,
        birthDate: _birth,
        status: _status,
        nationalCode: toEnglishDigits(_nationalCode.text).trim(),
        province: _province.text,
        city: _city.text,
        address: _address.text,
        heightCm: _int(_height.text),
        weightKg: _int(_weight.text),
        hasIllness: _hasIllness,
        illnessNote: _illnessNote.text,
        hasSurgery: _hasSurgery,
        surgeryNote: _surgeryNote.text,
        insurance: _insurance,
        disciplines: _disciplines.toList(),
        jobTitle: _jobTitle,
        professionalHistory: _history.text,
        educationDocs: _split(_educationDocs.text),
        professionalDocs: _split(_professionalDocs.text),
        fixedIncome: _int(_fixedIncome.text),
        commissionPercent: _int(_commission.text),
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
    final steps = _steps;
    final current = steps[_step];
    final isLast = _step == steps.length - 1;
    return WizardChrome(
      title: _isEdit ? 'ویرایش کاربر' : 'افزودن ${_kind.label}',
      step: _step,
      total: steps.length,
      nextLabel: isLast ? (_isEdit ? 'ذخیره تغییرات' : 'ثبت کاربر') : 'بعدی',
      onNext: _saving ? null : () => _next(),
      onBack: _step == 0 ? null : () => setState(() => _step--),
      busy: _saving,
      child: switch (current) {
        _UserStep.kind => _kindStep(),
        _UserStep.identity => _identityStep(),
        _UserStep.athlete => _athleteStep(),
        _UserStep.job => _jobStep(),
        _UserStep.review => _reviewStep(),
      },
    );
  }

  // ---------- مراحل ----------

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
          _field('کد ملی', _nationalCode, type: TextInputType.number),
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
          _field('استان', _province),
          _field('شهر', _city),
          _field('نشانی منزل', _address, maxLines: 2),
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

  Widget _athleteStep() => Column(
        children: [
          CupertinoFormSection.insetGrouped(
            header: Text(_titleOf(_UserStep.athlete)),
            children: [
              _field('قد (سانتی‌متر)', _height, type: TextInputType.number),
              _field('وزن (کیلوگرم)', _weight, type: TextInputType.number),
              _yesNoRow('سابقه‌ی بیماری', _hasIllness,
                  (v) => setState(() => _hasIllness = v)),
              if (_hasIllness)
                _field('توضیح بیماری', _illnessNote, maxLines: 2),
              _yesNoRow('سابقه‌ی جراحی', _hasSurgery,
                  (v) => setState(() => _hasSurgery = v)),
              if (_hasSurgery)
                _field('توضیح جراحی', _surgeryNote, maxLines: 2),
              CupertinoFormRow(
                prefix: const Text('بیمه ورزشی'),
                child: Text(_insurance.label, style: AppText.caption(context)),
              ),
            ],
          ),
          CupertinoFormSection.insetGrouped(
            header: const Text('رشته‌های فعالیت'),
            footer: const Text('یک یا چند رشته را انتخاب کنید.'),
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s3),
                child: _chips(
                  kSportDisciplines,
                  (o) => _disciplines.contains(o),
                  (o) => setState(() => _disciplines.contains(o)
                      ? _disciplines.remove(o)
                      : _disciplines.add(o)),
                ),
              ),
            ],
          ),
        ],
      );

  Widget _jobStep() => Column(
        children: [
          if (_kind == PersonKind.staff)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s2),
              child: CupertinoFormSection.insetGrouped(
                header: const Text('عنوان شغلی'),
                footer: const Text('عنوان را از فهرست انتخاب کنید یا با دکمه‌ی (+) عنوان جدید بسازید.'),
                children: [
                  JobTitleSection(
                    selected: _jobTitle.isEmpty ? null : _jobTitle,
                    onSelected: (v) => setState(() => _jobTitle = v ?? ''),
                    header: '',
                  ),
                ],
              ),
            ),
          CupertinoFormSection.insetGrouped(
            header: Text(_titleOf(_UserStep.job)),
            children: [
              _field('سابقه‌ی حرفه‌ای', _history, maxLines: 3),
              _field('مدارک تحصیلی', _educationDocs, placeholder: 'با «،» جدا کنید'),
              _field('مدارک حرفه‌ای', _professionalDocs, placeholder: 'با «،» جدا کنید'),
              _field('درآمد ثابت ماهانه', _fixedIncome,
                  type: TextInputType.number, placeholder: 'به تومان'),
              _field('کمیسیون (درصد)', _commission, type: TextInputType.number),
            ],
          ),
        ],
      );

  Widget _reviewStep() {
    final athlete = _kind != PersonKind.staff;
    final job = _kind != PersonKind.athlete;
    return Column(
      children: [
        CupertinoListSection.insetGrouped(
          header: const Text('اطلاعات کاربری'),
          children: [
            InfoRow(label: 'نام', value: _name.text.trim()),
            InfoRow(label: 'موبایل', value: toPersianDigits(_phone.text.trim())),
            InfoRow(label: 'کد ملی', value: toPersianDigits(_nationalCode.text.trim())),
            InfoRow(label: 'نشانی', value: _address.text.trim().isEmpty ? '—' : _address.text.trim()),
          ],
        ),
        if (athlete)
          CupertinoListSection.insetGrouped(
            header: const Text('اطلاعات ورزشی'),
            children: [
              InfoRow(label: 'قد / وزن',
                  value: '${toPersianDigits(_height.text)} / ${toPersianDigits(_weight.text)}'),
              InfoRow(label: 'رشته‌ها',
                  value: _disciplines.isEmpty ? '—' : _disciplines.join('، ')),
            ],
          ),
        if (job)
          CupertinoListSection.insetGrouped(
            header: const Text('اطلاعات شغلی'),
            children: [
              if (_kind == PersonKind.staff)
                InfoRow(label: 'عنوان شغلی', value: _jobTitle),
              InfoRow(label: 'درآمد ثابت', value: formatToman(_int(_fixedIncome.text))),
              InfoRow(label: 'کمیسیون', value: '${toPersianDigits(_commission.text)} درصد'),
            ],
          ),
      ],
    );
  }

  // ---------- کمک‌ها ----------

  CupertinoTextFormFieldRow _field(
    String label,
    TextEditingController c, {
    TextInputType? type,
    String? placeholder,
    int? maxLines = 1,
  }) =>
      CupertinoTextFormFieldRow(
        prefix: Text(label),
        controller: c,
        keyboardType: type,
        placeholder: placeholder,
        maxLines: maxLines,
      );

  Widget _yesNoRow(String label, bool value, ValueChanged<bool> onChanged) =>
      CupertinoFormRow(
        prefix: Text(label),
        child: CupertinoSlidingSegmentedControl<bool>(
          groupValue: value,
          onValueChanged: (v) {
            if (v != null) onChanged(v);
          },
          children: const {
            true: Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('بله')),
            false: Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('خیر')),
          },
        ),
      );

  Widget _chips(
    List<String> options,
    bool Function(String) selected,
    void Function(String) onTap,
  ) {
    final c = AppColors.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: Size.zero,
            borderRadius: BorderRadius.circular(AppRadius.chip),
            color: selected(o) ? c.accent : c.fill,
            onPressed: () => onTap(o),
            child: Text(
              o,
              style: AppText.body.copyWith(
                fontSize: 14,
                color: selected(o) ? c.onAccent : c.label,
              ),
            ),
          ),
      ],
    );
  }
}
