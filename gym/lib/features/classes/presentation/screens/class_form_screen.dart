import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/jalali_date_field.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/class_draft.dart';
import '../../domain/class_session.dart';
import '../../domain/gym_class.dart';
import '../providers/classes_providers.dart';

class _SessionInput {
  _SessionInput(this.date, this.start, this.end);

  DateTime date;
  String start;
  String end;
}

class ClassFormScreen extends ConsumerStatefulWidget {
  const ClassFormScreen({super.key});

  @override
  ConsumerState<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends ConsumerState<ClassFormScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _capacity = TextEditingController(text: '۱۰');
  final _price = TextEditingController();

  final Set<UserId> _coachIds = {};
  final List<_SessionInput> _sessions = [];

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final date = DateTime.now().add(const Duration(days: 1));

    _sessions.add(
      _SessionInput(
        DateTime(date.year, date.month, date.day),
        '09:00',
        '10:00',
      ),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _capacity.dispose();
    _price.dispose();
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
              CupertinoTextFormFieldRow(
                prefix: const Text('عنوان کلاس'),
                controller: _title,
                placeholder: 'مثلاً بسکتبال نوجوانان',
              ),
              CupertinoFormRow(
                prefix: const Text('مربیان'),
                child: coaches.when(
                  loading: () => const CupertinoActivityIndicator(),
                  error: (_, __) => const Text('خطا در دریافت مربیان'),
                  data: _coachPicker,
                ),
              ),
            ],
          ),
          CupertinoFormSection.insetGrouped(
            header: const Text('برنامه جلسات'),
            footer: const Text(
              'برای هر جلسه تاریخ و ساعت مستقل تعیین کنید؛ '
              'ترتیب و فاصله جلسات محدودیتی ندارد.',
            ),
            children: [
              for (var i = 0; i < _sessions.length; i++) _sessionTile(i),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s2),
                child: CupertinoButton(
                  color: AppColors.blue3,
                  borderRadius: BorderRadius.circular(10),
                  onPressed: _saving ? null : _addSession,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.add,
                        color: AppColors.neutral1,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'افزودن جلسه',
                        style: TextStyle(color: AppColors.neutral1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          CupertinoFormSection.insetGrouped(
            header: const Text('ظرفیت و هزینه'),
            children: [
              CupertinoTextFormFieldRow(
                prefix: const Text('ظرفیت'),
                controller: _capacity,
                keyboardType: TextInputType.number,
              ),
              CupertinoTextFormFieldRow(
                prefix: const Text('شهریه (تومان)'),
                controller: _price,
                keyboardType: TextInputType.number,
              ),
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
                  padding: const EdgeInsets.all(AppSpacing.s3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _coachPicker(List<PersonRecord> items) {
    if (items.isEmpty) {
      return CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => context.push('/users/coaches'),
        child: const Text('ابتدا مربی ثبت کنید'),
      );
    }

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final person in items)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            color: _coachIds.contains(person.user.id)
                ? AppColors.blue1
                : AppColors.neutral2,
            onPressed: () {
              setState(() {
                if (_coachIds.contains(person.user.id)) {
                  _coachIds.remove(person.user.id);
                } else {
                  _coachIds.add(person.user.id);
                }
              });
            },
            child: Text(
              '${_coachIds.contains(person.user.id) ? '✓ ' : ''}'
              '${person.user.fullName}',
              style: AppText.caption.copyWith(
                color: AppColors.neutral4,
              ),
            ),
          ),
      ],
    );
  }

  Widget _sessionTile(int index) {
    final session = _sessions[index];

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'جلسه ${toPersianDigits('${index + 1}')}',
                style: AppText.heading,
              ),
              const Spacer(),

              // Collection-if: بدون آکولاد
              if (_sessions.length > 1)
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    setState(() {
                      _sessions.removeAt(index);
                    });
                  },
                  child: const Icon(
                    CupertinoIcons.trash,
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
          CupertinoFormRow(
            prefix: const Text('تاریخ'),
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              alignment: AlignmentDirectional.centerEnd,
              onPressed: () => _pickDate(index),
              child: Text(
                '${formatJalaliLong(session.date)} · '
                '${_weekday(session.date)}',
                style: AppText.body,
              ),
            ),
          ),
          CupertinoFormRow(
            prefix: const Text('ساعت شروع'),
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              alignment: AlignmentDirectional.centerEnd,
              onPressed: () => _pickTime(index, true),
              child: Text(
                toPersianDigits(session.start),
                style: AppText.body,
              ),
            ),
          ),
          CupertinoFormRow(
            prefix: const Text('ساعت پایان'),
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              alignment: AlignmentDirectional.centerEnd,
              onPressed: () => _pickTime(index, false),
              child: Text(
                toPersianDigits(session.end),
                style: AppText.body,
              ),
            ),
          ),
          Container(
            height: 1,
            color: AppColors.separator,
          ),
        ],
      ),
    );
  }

  String _weekday(DateTime date) {
    return const [
      'دوشنبه',
      'سه‌شنبه',
      'چهارشنبه',
      'پنجشنبه',
      'جمعه',
      'شنبه',
      'یکشنبه',
    ][date.weekday - 1];
  }

  Future<void> _pickDate(int index) async {
    final value = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (_) => JalaliDatePickerSheet(
        initial: _sessions[index].date,
        firstYear: 1300,
      ),
    );

    if (value != null && mounted) {
      setState(() {
        _sessions[index].date = DateTime(
          value.year,
          value.month,
          value.day,
        );
      });
    }
  }

  Future<void> _pickTime(int index, bool isStart) async {
    final oldTime =
        (isStart ? _sessions[index].start : _sessions[index].end).split(':');

    var selected = DateTime(
      2020,
      1,
      1,
      int.parse(oldTime[0]),
      int.parse(oldTime[1]),
    );

    final accepted = await showCupertinoModalPopup<bool>(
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
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('انصراف'),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('تأیید'),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: selected,
                  use24hFormat: true,
                  onDateTimeChanged: (value) {
                    selected = value;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (accepted == true && mounted) {
      setState(() {
        if (isStart) {
          _sessions[index].start = _time(selected);
        } else {
          _sessions[index].end = _time(selected);
        }
      });
    }
  }

  String _time(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  void _addSession() {
    final date = DateTime.now().add(
      Duration(days: _sessions.length + 1),
    );

    setState(() {
      _sessions.add(
        _SessionInput(
          DateTime(date.year, date.month, date.day),
          '09:00',
          '10:00',
        ),
      );
    });
  }

  DateTime _at(DateTime date, String time) {
    final parts = time.split(':');

    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  int? _number(String value) {
    return int.tryParse(toEnglishDigits(value).trim());
  }

  Future<void> _save() async {
    final capacity = _number(_capacity.text);
    final price = _number(_price.text);

    if (_title.text.trim().length < 2 ||
        _coachIds.isEmpty ||
        _sessions.isEmpty ||
        capacity == null ||
        capacity < 1 ||
        price == null ||
        price < 0) {
      await _alert(
        'عنوان، حداقل یک مربی، یک جلسه، ظرفیت و شهریه معتبر وارد کنید.',
      );
      return;
    }

    final drafts = _sessions
        .map(
          (session) => ClassSessionDraft(
            startsAt: _at(session.date, session.start),
            endsAt: _at(session.date, session.end),
          ),
        )
        .toList();

    if (drafts.any((session) => !session.endsAt.isAfter(session.startsAt))) {
      await _alert(
        'ساعت پایان هر جلسه باید بعد از ساعت شروع باشد.',
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await ref.read(classesRepositoryProvider).createClass(
            gymId: ref.read(currentGymIdProvider),
            draft: GymClassDraft(
              title: _title.text,
              description: _description.text,
              coachIds: _coachIds.toList(),
              sessions: drafts,
              capacity: capacity,
              priceToman: price,
            ),
          );

      ref.invalidate(classesProvider);

      if (mounted) {
        context.go('/classes');
      }
    } on ClassesException catch (error) {
      if (mounted) {
        await _alert(error.message);
      }
    } catch (_) {
      if (mounted) {
        await _alert('ذخیره کلاس ناموفق بود.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Future<void> _alert(String message) {
    return showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('باشه'),
          ),
        ],
      ),
    );
  }
}
