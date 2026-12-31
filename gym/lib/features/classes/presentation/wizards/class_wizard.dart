import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/jalali_date_field.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/class_draft.dart';
import '../../domain/class_session.dart';
import '../../domain/gym_class.dart';
import '../providers/classes_providers.dart';
import '../widgets/class_widgets.dart';

class _SessionInput {
  _SessionInput(this.startsAt, this.endsAt);
  DateTime startsAt;
  DateTime endsAt;
}

/// فرایند سه‌مرحله‌ای افزودن کلاس: مشخصات و مربیان، جلسات، ظرفیت و بررسی.
class ClassWizard extends ConsumerStatefulWidget {
  const ClassWizard({super.key});

  @override
  ConsumerState<ClassWizard> createState() => _ClassWizardState();
}

class _ClassWizardState extends ConsumerState<ClassWizard> {
  int _step = 0;
  bool _saving = false;

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _capacity = TextEditingController(text: '10');
  final _price = TextEditingController();
  final Set<UserId> _coachIds = {};
  final List<_SessionInput> _sessions = [];

  @override
  void initState() {
    super.initState();
    _sessions.add(_newSession(0));
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _capacity.dispose();
    _price.dispose();
    super.dispose();
  }

  _SessionInput _newSession(int index) {
    final d = DateTime.now().add(Duration(days: index + 1));
    final day = DateTime(d.year, d.month, d.day);
    return _SessionInput(
      day.add(const Duration(hours: 9)),
      day.add(const Duration(hours: 10)),
    );
  }

  int _int(String s) => int.tryParse(toEnglishDigits(s).trim()) ?? -1;

  /// خطای مرحله‌ی جاری، یا null اگر معتبر است.
  String? _validate(int step) {
    switch (step) {
      case 0:
        if (_title.text.trim().length < 2) {
          return 'عنوان کلاس باید حداقل دو حرف باشد.';
        }
        if (_coachIds.isEmpty) return 'حداقل یک مربی انتخاب کنید.';
        return null;
      case 1:
        if (_sessions.isEmpty) return 'حداقل یک جلسه تعریف کنید.';
        for (final s in _sessions) {
          if (!s.endsAt.isAfter(s.startsAt)) {
            return 'ساعت پایان هر جلسه باید بعد از ساعت شروع باشد.';
          }
        }
        return null;
      case 2:
        if (_int(_capacity.text) < 1) return 'ظرفیت باید حداقل ۱ باشد.';
        if (_int(_price.text) < 0) return 'شهریه معتبر نیست.';
        return null;
    }
    return null;
  }

  Future<void> _next() async {
    final error = _validate(_step);
    if (error != null) {
      await showAppMessage(context, error);
      return;
    }
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    await _save();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(classesRepositoryProvider).createClass(
            gymId: ref.read(currentGymIdProvider),
            draft: GymClassDraft(
              title: _title.text.trim(),
              description: _description.text.trim(),
              coachIds: _coachIds.toList(),
              sessions: [
                for (final s in _sessions)
                  ClassSessionDraft(startsAt: s.startsAt, endsAt: s.endsAt),
              ],
              capacity: _int(_capacity.text),
              priceToman: _int(_price.text),
            ),
          );
      ref.invalidate(classesProvider);
      if (mounted) Navigator.of(context).pop(true);
    } on ClassesException catch (e) {
      if (mounted) await showAppMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate(_SessionInput s) async {
    final picked = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (_) => JalaliDatePickerSheet(
        initial: s.startsAt,
        firstYear: 1300,
      ),
    );
    if (picked == null) return;
    setState(() {
      s.startsAt = DateTime(picked.year, picked.month, picked.day,
          s.startsAt.hour, s.startsAt.minute);
      s.endsAt = DateTime(picked.year, picked.month, picked.day,
          s.endsAt.hour, s.endsAt.minute);
    });
  }

  Future<void> _pickTime(_SessionInput s, {required bool start}) async {
    final base = start ? s.startsAt : s.endsAt;
    var picked = base;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoPopupSurface(
        child: SizedBox(
          height: 280,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('انصراف'),
                  ),
                  CupertinoButton(
                    onPressed: () {
                      setState(() {
                        if (start) {
                          s.startsAt = picked;
                        } else {
                          s.endsAt = picked;
                        }
                      });
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('تأیید'),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: true,
                  initialDateTime: base,
                  onDateTimeChanged: (d) => picked = d,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WizardChrome(
      title: 'افزودن کلاس',
      step: _step,
      total: 3,
      nextLabel: _step == 2 ? 'ثبت کلاس' : 'بعدی',
      onNext: _saving ? null : () => _next(),
      onBack: _step == 0 ? null : () => setState(() => _step--),
      busy: _saving,
      child: switch (_step) {
        0 => _infoStep(),
        1 => _sessionsStep(),
        _ => _pricingStep(),
      },
    );
  }

  Widget _infoStep() {
    final coaches = ref.watch(coachesProvider);
    return Column(
      children: [
        CupertinoFormSection.insetGrouped(
          header: const Text('مشخصات کلاس'),
          children: [
            CupertinoTextFormFieldRow(
              prefix: const Text('عنوان'),
              controller: _title,
              placeholder: 'مثلاً بدنسازی صبح',
            ),
            CupertinoTextFormFieldRow(
              prefix: const Text('توضیحات'),
              controller: _description,
              maxLines: 3,
            ),
          ],
        ),
        CupertinoFormSection.insetGrouped(
          header: const Text('مربیان'),
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s3),
              child: coaches.when(
                loading: () => const CupertinoActivityIndicator(),
                error: (_, __) => const Text('خطا در دریافت مربیان'),
                data: (items) => _coachChips(items),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _coachChips(List<PersonRecord> items) {
    final c = AppColors.of(context);
    if (items.isEmpty) return const Text('مربی‌ای ثبت نشده است.');
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in items)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: Size.zero,
            borderRadius: BorderRadius.circular(AppRadius.chip),
            color: _coachIds.contains(p.user.id) ? c.accent : c.fill,
            onPressed: () => setState(() {
              _coachIds.contains(p.user.id)
                  ? _coachIds.remove(p.user.id)
                  : _coachIds.add(p.user.id);
            }),
            child: Text(
              p.user.fullName,
              style: AppText.body.copyWith(
                fontSize: 14,
                color: _coachIds.contains(p.user.id) ? c.onAccent : c.label,
              ),
            ),
          ),
      ],
    );
  }

  Widget _sessionsStep() {
    return CupertinoFormSection.insetGrouped(
      header: const Text('برنامه جلسات'),
      footer: const Text('هر جلسه تاریخ و ساعت شروع و پایان دارد.'),
      children: [
        for (var i = 0; i < _sessions.length; i++) _sessionTile(i),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s3),
          child: AppPrimaryButton(
            label: 'افزودن جلسه',
            icon: CupertinoIcons.add,
            onPressed: () => setState(
                () => _sessions.add(_newSession(_sessions.length))),
          ),
        ),
      ],
    );
  }

  Widget _sessionTile(int index) {
    final s = _sessions[index];
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _pickDate(s),
                  child: Text(formatJalaliLong(s.startsAt), style: AppText.body),
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                onPressed: _sessions.length == 1
                    ? null
                    : () => setState(() => _sessions.removeAt(index)),
                child: Icon(CupertinoIcons.trash, size: 20, color: c.danger),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Row(
            children: [
              Expanded(
                child: _TimeChip(
                  label: 'شروع',
                  time: formatHm(s.startsAt),
                  onTap: () => _pickTime(s, start: true),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: _TimeChip(
                  label: 'پایان',
                  time: formatHm(s.endsAt),
                  onTap: () => _pickTime(s, start: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pricingStep() {
    final coachCount = _coachIds.length;
    return Column(
      children: [
        CupertinoFormSection.insetGrouped(
          header: const Text('ظرفیت و هزینه'),
          children: [
            CupertinoTextFormFieldRow(
              prefix: const Text('ظرفیت'),
              controller: _capacity,
              keyboardType: TextInputType.number,
            ),
            CupertinoTextFormFieldRow(
              prefix: const Text('شهریه'),
              controller: _price,
              keyboardType: TextInputType.number,
              placeholder: 'به تومان',
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('خلاصه'),
          children: [
            InfoRow(label: 'عنوان', value: _title.text.trim()),
            InfoRow(label: 'مربیان', value: '${toPersianDigits('$coachCount')} نفر'),
            InfoRow(
                label: 'جلسات',
                value: '${toPersianDigits('${_sessions.length}')} جلسه'),
          ],
        ),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.label, required this.time, required this.onTap});

  final String label;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: c.fill,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          children: [
            Text(label, style: AppText.caption(context)),
            const Spacer(),
            Text(time, style: AppText.body),
          ],
        ),
      ),
    );
  }
}
