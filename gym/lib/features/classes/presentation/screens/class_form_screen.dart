import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/class_draft.dart';
import '../../domain/gym_class.dart';
import '../providers/classes_providers.dart';

const _weekdays = <String>[
  'شنبه',
  'یکشنبه',
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
];

class ClassFormScreen extends ConsumerStatefulWidget {
  const ClassFormScreen({super.key});

  @override
  ConsumerState<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends ConsumerState<ClassFormScreen> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _capacity;
  late final TextEditingController _price;
  late final TextEditingController _duration;

  UserId? _coachId;
  String _weekday = _weekdays.first;
  String _startTime = '08:00';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController();
    _description = TextEditingController();
    _capacity = TextEditingController(text: '۱۰');
    _price = TextEditingController();
    _duration = TextEditingController(text: '۶۰');
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _capacity.dispose();
    _price.dispose();
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coaches = ref.watch(coachesProvider);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('افزودن کلاس'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _saving ? null : () => context.pop(),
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
          CupertinoFormSection.insetGrouped(
            header: const Text('مشخصات کلاس'),
            children: [
              _field('عنوان کلاس', _title,
                  placeholder: 'مثلاً بدنسازی مقدماتی'),
              CupertinoFormRow(
                prefix: const Text('مربی'),
                child: coaches.when(
                  loading: () => const Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: CupertinoActivityIndicator(),
                  ),
                  error: (_, __) => CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => ref.invalidate(coachesProvider),
                    child: const Text('بارگذاری مجدد'),
                  ),
                  data: (items) => _coachSelector(items),
                ),
              ),
              CupertinoFormRow(
                prefix: const Text('روز برگزاری'),
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
                  onPressed: _saving ? null : _chooseWeekday,
                  child: Text(_weekday, style: AppText.body),
                ),
              ),
              CupertinoFormRow(
                prefix: const Text('ساعت شروع'),
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerEnd,
                  onPressed: _saving ? null : _chooseTime,
                  child: Text(
                    toPersianDigits(_startTime),
                    style: AppText.body,
                  ),
                ),
              ),
              _field(
                'مدت (دقیقه)',
                _duration,
                type: TextInputType.number,
              ),
            ],
          ),
          CupertinoFormSection.insetGrouped(
            header: const Text('ظرفیت و هزینه'),
            children: [
              _field('ظرفیت', _capacity, type: TextInputType.number),
              _field('شهریه (تومان)', _price, type: TextInputType.number),
            ],
          ),
          CupertinoFormSection.insetGrouped(
            header: const Text('توضیحات'),
            children: [
              CupertinoFormRow(
                child: CupertinoTextField(
                  controller: _description,
                  placeholder: 'توضیحات و شرایط شرکت در کلاس',
                  minLines: 3,
                  maxLines: 5,
                  textAlign: TextAlign.start,
                  padding: const EdgeInsets.all(AppSpacing.s3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _coachSelector(List<PersonRecord> coaches) {
    if (coaches.isEmpty) {
      return CupertinoButton(
        padding: EdgeInsets.zero,
        alignment: AlignmentDirectional.centerEnd,
        onPressed: () => context.push('/users/coaches'),
        child: const Text('ابتدا مربی ثبت کنید'),
      );
    }
    PersonRecord? selected;
    for (final coach in coaches) {
      if (coach.user.id == _coachId) {
        selected = coach;
        break;
      }
    }
    final label = selected?.user.fullName ?? 'انتخاب مربی';

    return CupertinoButton(
      padding: EdgeInsets.zero,
      alignment: AlignmentDirectional.centerEnd,
      onPressed: _saving ? null : () => _chooseCoach(coaches),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label, style: AppText.body)),
          const SizedBox(width: AppSpacing.s1),
          const Icon(CupertinoIcons.chevron_down, size: 14),
        ],
      ),
    );
  }

  CupertinoTextFormFieldRow _field(
    String label,
    TextEditingController controller, {
    TextInputType? type,
    String? placeholder,
  }) =>
      CupertinoTextFormFieldRow(
        prefix: Text(label),
        controller: controller,
        keyboardType: type,
        placeholder: placeholder,
        textAlign: TextAlign.end,
      );

  Future<void> _chooseCoach(List<PersonRecord> coaches) async {
    final selected = await showCupertinoModalPopup<UserId>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('انتخاب مربی'),
        actions: [
          for (final coach in coaches)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(coach.user.id),
              child: Text(coach.user.fullName),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('انصراف'),
        ),
      ),
    );
    if (selected != null && mounted) setState(() => _coachId = selected);
  }

  Future<void> _chooseWeekday() async {
    final selected = await showCupertinoModalPopup<String>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('روز برگزاری'),
        actions: [
          for (final day in _weekdays)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(day),
              child: Text(day),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('انصراف'),
        ),
      ),
    );
    if (selected != null && mounted) setState(() => _weekday = selected);
  }

  Future<void> _chooseTime() async {
    final initial = _parseTime(_startTime);
    var selected = initial;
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
                      Navigator.of(ctx).pop();
                      if (mounted) {
                        setState(() => _startTime = _formatTime(selected));
                      }
                    },
                    child: const Text('تأیید'),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: initial,
                  use24hFormat: true,
                  onDateTimeChanged: (value) => selected = value,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DateTime _parseTime(String value) {
    final parts = value.split(':');
    return DateTime(2020, 1, 1, int.parse(parts[0]), int.parse(parts[1]));
  }

  String _formatTime(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  int? _number(String value) => int.tryParse(toEnglishDigits(value).trim());

  String? _validate() {
    if (_title.text.trim().length < 2) return 'عنوان کلاس را وارد کنید.';
    if (_coachId == null) return 'مربی کلاس را انتخاب کنید.';
    final capacity = _number(_capacity.text);
    if (capacity == null || capacity < 1) return 'ظرفیت باید حداقل ۱ نفر باشد.';
    final price = _number(_price.text);
    if (price == null || price < 0)
      return 'شهریه را به‌صورت عدد معتبر وارد کنید.';
    final duration = _number(_duration.text);
    if (duration == null || duration < 1 || duration > 600) {
      return 'مدت کلاس باید بین ۱ تا ۶۰۰ دقیقه باشد.';
    }
    return null;
  }

  Future<void> _save() async {
    final error = _validate();
    if (error != null) {
      await _alert(error);
      return;
    }

    setState(() => _saving = true);
    try {
      final draft = GymClassDraft(
        title: _title.text.trim(),
        description: _description.text.trim(),
        coachId: _coachId!,
        weekday: _weekday,
        startTime: _startTime,
        durationMinutes: _number(_duration.text)!,
        capacity: _number(_capacity.text)!,
        priceToman: _number(_price.text)!,
      );
      await ref.read(classesRepositoryProvider).createClass(
            gymId: ref.read(currentGymIdProvider),
            draft: draft,
          );
      ref.invalidate(classesProvider);
      ref.invalidate(coachesProvider);
      if (mounted) context.go('/classes');
    } on ClassesException catch (e) {
      if (mounted) await _alert(e.message);
    } catch (_) {
      if (mounted)
        await _alert('ذخیره کلاس با خطا مواجه شد. دوباره تلاش کنید.');
    } finally {
      if (mounted) setState(() => _saving = false);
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
