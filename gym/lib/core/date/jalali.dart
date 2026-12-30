import 'package:shamsi_date/shamsi_date.dart';
import '../utils/format.dart';

const jalaliMonthNames = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// مثال: ۱۴۰۵/۱۰/۰۹
String formatJalali(DateTime date) {
  final j = Jalali.fromDateTime(date);
  return toPersianDigits('${j.year}/${_two(j.month)}/${_two(j.day)}');
}

/// مثال: ۹ دی ۱۴۰۵
String formatJalaliLong(DateTime date) {
  final j = Jalali.fromDateTime(date);
  return toPersianDigits('${j.day} ${jalaliMonthNames[j.month - 1]} ${j.year}');
}

/// سن بر اساس تاریخ میلادی تولد (سن واقعی، مستقل از تقویم نمایش)
int ageFrom(DateTime birth, {DateTime? now}) {
  final today = now ?? DateTime.now();
  var age = today.year - birth.year;
  if (today.month < birth.month ||
      (today.month == birth.month && today.day < birth.day)) {
    age--;
  }
  return age;
}

/// تعداد روزهای یک ماه شمسی
int jalaliMonthLength(int year, int month) {
  final start = Jalali(year, month, 1).toDateTime();
  final next =
      month == 12 ? Jalali(year + 1, 1, 1) : Jalali(year, month + 1, 1);
  return next.toDateTime().difference(start).inDays;
}
