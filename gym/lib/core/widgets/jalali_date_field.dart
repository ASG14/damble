import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../date/jalali.dart';
import '../design/app_tokens.dart';
import '../utils/format.dart';

/// ردیف فرم برای انتخاب تاریخ با تقویم شمسی. مقدار در ورودی و خروجی میلادی است.
class JalaliDateField extends StatelessWidget {
  const JalaliDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstYear = 1300,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final int firstYear;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return CupertinoFormRow(
      prefix: Text(label),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          final picked = await showCupertinoModalPopup<DateTime>(
            context: context,
            builder: (_) => JalaliDatePickerSheet(
              initial: value ?? DateTime.now(),
              firstYear: firstYear,
            ),
          );
          if (picked != null) onChanged(picked);
        },
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            value == null ? 'انتخاب' : formatJalaliLong(value!),
            style: AppText.body.copyWith(
              color: value == null ? c.secondaryLabel : c.label,
            ),
          ),
        ),
      ),
    );
  }
}

class JalaliDatePickerSheet extends StatefulWidget {
  const JalaliDatePickerSheet({
    super.key,
    required this.initial,
    required this.firstYear,
  });

  final DateTime initial;
  final int firstYear;

  @override
  State<JalaliDatePickerSheet> createState() => _JalaliDatePickerSheetState();
}

class _JalaliDatePickerSheetState extends State<JalaliDatePickerSheet> {
  late int _year;
  late int _month;
  late int _day;
  late final int _lastYear;
  late final FixedExtentScrollController _yearCtrl;
  late final FixedExtentScrollController _monthCtrl;
  late final FixedExtentScrollController _dayCtrl;

  @override
  void initState() {
    super.initState();
    final j = Jalali.fromDateTime(widget.initial);
    _year = j.year;
    _month = j.month;
    _day = j.day;
    _lastYear = Jalali.fromDateTime(DateTime.now()).year + 1;
    _yearCtrl =
        FixedExtentScrollController(initialItem: _year - widget.firstYear);
    _monthCtrl = FixedExtentScrollController(initialItem: _month - 1);
    _dayCtrl = FixedExtentScrollController(initialItem: _day - 1);
  }

  @override
  void dispose() {
    _yearCtrl.dispose();
    _monthCtrl.dispose();
    _dayCtrl.dispose();
    super.dispose();
  }

  int get _daysInMonth => jalaliMonthLength(_year, _month);

  Widget _wheel({
    required FixedExtentScrollController controller,
    required int count,
    required String Function(int) label,
    required ValueChanged<int> onChanged,
  }) =>
      Expanded(
        child: CupertinoPicker(
          itemExtent: 36,
          scrollController: controller,
          onSelectedItemChanged: onChanged,
          children: [
            for (var i = 0; i < count; i++) Center(child: Text(label(i))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final yearCount = _lastYear - widget.firstYear + 1;
    return CupertinoPopupSurface(
      child: SizedBox(
        height: 320,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
              child: Row(
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('انصراف'),
                  ),
                  const Spacer(),
                  CupertinoButton(
                    onPressed: () => Navigator.of(context).pop(
                      Jalali(_year, _month, math.min(_day, _daysInMonth))
                          .toDateTime(),
                    ),
                    child: const Text('تأیید'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  _wheel(
                    controller: _dayCtrl,
                    count: _daysInMonth,
                    label: (i) => toPersianDigits('${i + 1}'),
                    onChanged: (i) => _day = i + 1,
                  ),
                  _wheel(
                    controller: _monthCtrl,
                    count: 12,
                    label: (i) => jalaliMonthNames[i],
                    onChanged: (i) => setState(() => _month = i + 1),
                  ),
                  _wheel(
                    controller: _yearCtrl,
                    count: yearCount,
                    label: (i) => toPersianDigits('${widget.firstYear + i}'),
                    onChanged: (i) =>
                        setState(() => _year = widget.firstYear + i),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
