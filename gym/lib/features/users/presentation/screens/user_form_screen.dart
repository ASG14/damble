import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/jalali_date_field.dart';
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

/// فرم افزودن (با kind) یا ویرایش (با editingId)
class UserFormScreen extends ConsumerWidget {
  const UserFormScreen({super.key, this.kind, this.editingId});

  final PersonKind? kind;
  final UserId? editingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = editingId;
    if (id == null) {
      return _FormBody(kind: kind ?? PersonKind.staff, record: null);
    }
    final detail = ref.watch(userDetailProvider(id));
    return detail.when(
      loading: () => const CupertinoPageScaffold(
        child: Center(child: CupertinoActivityIndicator()),
      ),
      error: (e, _) => CupertinoPageScaffold(
        child: Center(child: Text(e is UsersException ? e.message : 'خطا')),
      ),
      data: (record) => _FormBody(kind: record.kind, record: record),
    );
  }
}

class _FormBody extends ConsumerStatefulWidget {
  const _FormBody({required this.kind, required this.record});

  final PersonKind kind;
  final PersonRecord? record;

  @override
  ConsumerState<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends ConsumerState<_FormBody> {
  late PersonKind _kind;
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
  late List<TextEditingController> _all;

  Gender? _gender;
  DateTime? _birth;
  UserStatus _status = UserStatus.active;
  StaffRole _staffRole = StaffRole.receptionist;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    final u = r?.user;
    final p = r?.profile;

    _kind = widget.kind;
    _gender = u?.gender;
    _birth = u?.birthDate;
    _status = u?.status ?? UserStatus.active;

    _name = TextEditingController(text: u?.fullName ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _email = TextEditingController(text: u?.email ?? '');
    _job =
        TextEditingController(text: p is StaffProfile ? p.jobDescription : '');
    _salary = TextEditingController(
        text: p is StaffProfile ? '${p.monthlySalary}' : '');
    _hours = TextEditingController(
        text: p is StaffProfile ? '${p.weeklyHours}' : '');
    _staffRole = p is StaffProfile ? p.role : StaffRole.receptionist;
    _specialties = TextEditingController(
        text: p is CoachProfile ? p.specialties.join('، ') : '');
    _height =
        TextEditingController(text: p is AthleteProfile ? '${p.heightCm}' : '');
    _weight =
        TextEditingController(text: p is AthleteProfile ? '${p.weightKg}' : '');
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

  bool get _isEdit => widget.record != null;

  String get _kindHeader => switch (_kind) {
        PersonKind.staff => 'اطلاعات کاری',
        PersonKind.coach => 'تخصص',
        PersonKind.athlete => 'اطلاعات ورزشی',
      };

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(_isEdit ? 'ویرایش کاربر' : 'افزودن کاربر'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _close,
          child: const Text('انصراف'),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _saving ? null : _save,
          child: _saving
              ? const CupertinoActivityIndicator()
              : const Text('ذخیره'),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.s8),
        children: [
          if (!_isEdit)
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
          CupertinoFormSection.insetGrouped(
            header: const Text('مشخصات هویتی'),
            children: [
              _field('نام و نام خانوادگی', _name),
              _field('موبایل', _phone,
                  type: TextInputType.phone, placeholder: '09…'),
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
          ),
          CupertinoFormSection.insetGrouped(
            header: Text(_kindHeader),
            children: _kindFields(),
          ),
        ],
      ),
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

  String? _validate() {
    final errors = <String?>[
      UserValidators.fullName(_name.text),
      UserValidators.phone(_phone.text),
      UserValidators.email(_email.text),
    ];
    switch (_kind) {
      case PersonKind.staff:
        errors.add(UserValidators.number(_salary.text, label: 'حقوق ماهانه'));
        errors.add(UserValidators.number(_hours.text, label: 'ساعت کار'));
        break;
      case PersonKind.coach:
        break;
      case PersonKind.athlete:
        errors.add(UserValidators.number(_height.text, label: 'قد', min: 50));
        errors.add(UserValidators.number(_weight.text, label: 'وزن', min: 20));
        break;
    }
    for (final e in errors) {
      if (e != null) return e;
    }
    return null;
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
    final error = _validate();
    if (error != null) {
      await _alert(error);
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(usersRepositoryProvider);
      final gymId = ref.read(currentGymIdProvider);
      final draft = _buildDraft();

      final PersonRecord saved = widget.record == null
          ? await repo.create(gymId: gymId, draft: draft)
          : await repo.update(
              gymId: gymId,
              id: widget.record!.user.id,
              draft: draft,
            );

      for (final k in PersonKind.values) {
        ref.invalidate(usersFeedProvider(k));
      }
      ref.invalidate(coachesProvider);
      ref.invalidate(athletesProvider);
      ref.invalidate(userDetailProvider(saved.user.id));

      if (mounted) context.go('/users/profile/${saved.user.id.value}');
    } on UsersException catch (e) {
      if (mounted) await _alert(e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_kind.listRoute);
    }
  }

  Future<void> _alert(String message) => showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          content: Text(message),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('باشه'),
            ),
          ],
        ),
      );
}
