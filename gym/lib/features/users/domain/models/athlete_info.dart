enum SportsInsuranceStatus {
  notChecked('استعلام نشده'),
  valid('معتبر'),
  invalid('نامعتبر');

  const SportsInsuranceStatus(this.label);
  final String label;
}

/// رشته‌های ورزشی قابل انتخاب. فعلاً ثابت است و بعداً از تنظیمات باشگاه می‌آید.
const kSportDisciplines = <String>[
  'بدنسازی',
  'کراس‌فیت',
  'یوگا',
  'پیلاتس',
  'شنا',
  'کاراته',
  'تکواندو',
  'فوتبال',
  'والیبال',
  'تغذیه ورزشی',
];

/// اطلاعات ورزشی؛ پایه‌ی ورزشکار و مربی
final class AthleteInfo {
  const AthleteInfo({
    required this.heightCm,
    required this.weightKg,
    this.hasIllness = false,
    this.illnessNote = '',
    this.hasSurgery = false,
    this.surgeryNote = '',
    this.insurance = SportsInsuranceStatus.notChecked,
    this.disciplines = const [],
  });

  final int heightCm;
  final int weightKg;
  final bool hasIllness;
  final String illnessNote;
  final bool hasSurgery;
  final String surgeryNote;
  final SportsInsuranceStatus insurance;
  final List<String> disciplines;
}
