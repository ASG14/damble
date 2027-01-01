/// عناوین شغلی. این فهرست را مدیر باشگاه تعریف می‌کند (فعلاً نمونه‌ی ثابت).
const kJobTitles = <String>[
  'مدیر',
  'پذیرش',
  'حسابدار',
  'نظافت',
  'خدمات',
  'انباردار',
];

/// اطلاعات شغلی؛ پایه‌ی مربی و نیروی خدماتی
final class JobInfo {
  const JobInfo({
    this.professionalHistory = '',
    this.educationDocs = const [],
    this.professionalDocs = const [],
    this.fixedIncome = 0,
    this.commissionPercent = 0,
  });

  final String professionalHistory;
  final List<String> educationDocs;
  final List<String> professionalDocs;

  /// درآمد ثابت ماهانه (تومان)
  final int fixedIncome;

  /// درصد کمیسیون
  final int commissionPercent;
}
