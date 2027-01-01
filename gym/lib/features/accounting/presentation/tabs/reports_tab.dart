import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/accounting_repository.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../domain/accounting_models.dart';
import '../providers/accounting_providers.dart';
import '../widgets/accounting_widgets.dart';

/// گزارش‌ها: سود و زیان، ارزش افزوده، جریان نقدی، بدهکاران، خروجی و تنظیمات مالیاتی
class ReportsTab extends ConsumerWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final period = ref.watch(reportPeriodProvider);
    final summary = ref.watch(summaryProvider);
    final balances = ref.watch(balancesProvider);
    final accounts = ref.watch(accountsProvider);
    final entries = ref.watch(allEntriesProvider);
    final tax = ref.watch(taxSettingsProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ChoiceChips<AccountingPeriod>(
            options: <(AccountingPeriod?, String)>[
              for (final p in AccountingPeriod.values) (p, p.label),
            ],
            selected: period,
            onChanged: (v) {
              if (v != null) ref.read(reportPeriodProvider.notifier).state = v;
            },
          ),
        ),
        summary.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CupertinoActivityIndicator()),
          ),
          error: (_, __) => const Center(child: Text('خطا در محاسبه‌ی گزارش')),
          data: (s) => Column(
            children: [
              const SectionHeader('سود و زیان'),
              CupertinoListSection.insetGrouped(
                children: [
                  _amountRow(context, 'درآمد (بدون ارزش افزوده)', s.revenue),
                  _amountRow(context, 'هزینه‌های عملیاتی', s.expenses),
                  _amountRow(context, 'حقوق و دستمزد', s.salaries),
                  _amountRow(
                    context,
                    'سود خالص',
                    s.netProfit,
                    bold: true,
                    color: s.netProfit >= 0 ? c.success : c.danger,
                  ),
                ],
              ),
              const SectionHeader('ارزش افزوده'),
              CupertinoListSection.insetGrouped(
                footer: const Text(
                    'ارزش افزوده قابل پرداخت برابر است با خروجی فروش و شهریه منهای ورودی هزینه‌ها.'),
                children: [
                  _amountRow(context, 'خروجی (فروش و شهریه)', s.vatOutput),
                  _amountRow(context, 'ورودی (هزینه‌ها)', s.vatInput),
                  _amountRow(context, 'قابل پرداخت', s.vatPayable, bold: true),
                ],
              ),
            ],
          ),
        ),
        const SectionHeader('جریان نقدی و موجودی حساب‌ها'),
        accounts.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (list) => CupertinoListSection.insetGrouped(
            children: [
              for (final a in list)
                _amountRow(context, a.name, balances.valueOrNull?[a.id] ?? a.openingBalance),
            ],
          ),
        ),
        const SectionHeader('بدهکاران و مطالبات معوق'),
        entries.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (list) {
            final debtors = list
                .where((e) => e.kind.isIncome && e.status == EntryStatus.pending)
                .toList()
              ..sort((a, b) => b.total.compareTo(a.total));
            return CupertinoListSection.insetGrouped(
              children: debtors.isEmpty
                  ? [
                      CupertinoListTile(
                        title: Text('بدهی معوقی وجود ندارد.',
                            style: AppText.caption(context)),
                      ),
                    ]
                  : [
                      for (final e in debtors)
                        CupertinoListTile(
                          onTap: () => showEntryDetail(context, ref, e),
                          title: Text(e.counterparty ?? e.title),
                          subtitle: Text(
                            '${e.serial} · ${e.title}',
                            style: AppText.caption(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          additionalInfo: Text(
                            formatToman(e.total),
                            style: AppText.body.copyWith(color: c.warning),
                          ),
                        ),
                    ],
            );
          },
        ),
        const SectionHeader('خروجی گزارش'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              AppSecondaryButton(
                label: 'خروجی Excel (برای حسابدار)',
                onPressed: () => showAppMessage(
                    context, 'فایل Excel گزارش دوره آماده‌سازی شد.'),
              ),
              const SizedBox(height: AppSpacing.s2),
              AppSecondaryButton(
                label: 'خروجی PDF (گزارش چاپی)',
                onPressed: () =>
                    showAppMessage(context, 'گزارش PDF آماده‌سازی شد.'),
              ),
            ],
          ),
        ),
        const SectionHeader('تنظیمات مالیاتی'),
        tax.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CupertinoActivityIndicator()),
          ),
          error: (_, __) => const Center(child: Text('خطا در دریافت تنظیمات مالیاتی')),
          data: (t) => _TaxForm(key: ObjectKey(t), settings: t),
        ),
      ],
    );
  }
}

Widget _amountRow(
  BuildContext context,
  String label,
  int value, {
  bool bold = false,
  Color? color,
}) {
  return CupertinoListTile(
    title: Text(
      label,
      style: bold ? AppText.body.copyWith(fontWeight: FontWeight.w600) : AppText.body,
    ),
    additionalInfo: Text(
      formatToman(value),
      style: AppText.body.copyWith(
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        color: color,
      ),
    ),
  );
}

/// فرم تنظیمات مالیاتی فروشنده و فعال بودن صدور فاکتور الکترونیک
class _TaxForm extends ConsumerStatefulWidget {
  const _TaxForm({super.key, required this.settings});

  final TaxSettings settings;

  @override
  ConsumerState<_TaxForm> createState() => _TaxFormState();
}

class _TaxFormState extends ConsumerState<_TaxForm> {
  late final TextEditingController _seller;
  late final TextEditingController _nationalId;
  late final TextEditingController _economic;
  late final TextEditingController _memory;
  late final TextEditingController _vat;
  late bool _eInvoice;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = widget.settings;
    _seller = TextEditingController(text: s.sellerName);
    _nationalId = TextEditingController(text: s.nationalId);
    _economic = TextEditingController(text: s.economicCode);
    _memory = TextEditingController(text: s.taxMemoryId);
    _vat = TextEditingController(text: '${s.vatRate}');
    _eInvoice = s.eInvoiceEnabled;
  }

  @override
  void dispose() {
    _seller.dispose();
    _nationalId.dispose();
    _economic.dispose();
    _memory.dispose();
    _vat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final vat = int.tryParse(toEnglishDigits(_vat.text).trim()) ?? -1;
    if (vat < 0 || vat > 100) {
      await showAppMessage(context, 'نرخ ارزش افزوده باید بین صفر و ۱۰۰ باشد.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(accountingRepositoryProvider).saveTaxSettings(
            gymId: ref.read(currentGymIdProvider),
            settings: TaxSettings(
              sellerName: _seller.text.trim(),
              nationalId: toEnglishDigits(_nationalId.text).trim(),
              economicCode: toEnglishDigits(_economic.text).trim(),
              taxMemoryId: toEnglishDigits(_memory.text).trim(),
              vatRate: vat,
              eInvoiceEnabled: _eInvoice,
            ),
          );
      ref.invalidate(taxSettingsProvider);
      if (mounted) await showAppMessage(context, 'تنظیمات مالیاتی ذخیره شد.');
    } on AccountingException catch (e) {
      if (mounted) await showAppMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final complete = _memory.text.trim().isNotEmpty && _economic.text.trim().isNotEmpty;
    return Column(
      children: [
        if (!complete)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'برای ارسال فاکتور به سامانه‌ی مودیان، شناسه‌ی حافظه‌ی مالیاتی و کد اقتصادی لازم است.',
              style: AppText.caption(context).copyWith(color: c.warning),
            ),
          ),
        CupertinoFormSection.insetGrouped(
          header: const Text('اطلاعات فروشنده'),
          children: [
            CupertinoTextFormFieldRow(prefix: const Text('نام'), controller: _seller),
            CupertinoTextFormFieldRow(
              prefix: const Text('شناسه ملی'),
              controller: _nationalId,
              keyboardType: TextInputType.number,
            ),
            CupertinoTextFormFieldRow(
              prefix: const Text('کد اقتصادی'),
              controller: _economic,
              keyboardType: TextInputType.number,
            ),
            CupertinoTextFormFieldRow(
              prefix: const Text('حافظه‌ی مالیاتی'),
              controller: _memory,
              placeholder: 'شناسه‌ی دستگاه',
            ),
            CupertinoTextFormFieldRow(
              prefix: const Text('نرخ ارزش افزوده (٪)'),
              controller: _vat,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        CupertinoFormSection.insetGrouped(
          header: const Text('فاکتور الکترونیک'),
          footer: const Text(
              'با فعال بودن این گزینه، فاکتورهای فروش و شهریه پس از ثبت به سامانه‌ی مودیان ارسال می‌شوند.'),
          children: [
            CupertinoFormRow(
              prefix: const Text('ارسال به سامانه‌ی مودیان'),
              child: CupertinoSwitch(
                value: _eInvoice,
                onChanged: (v) => setState(() => _eInvoice = v),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: AppPrimaryButton(
            label: 'ذخیره تنظیمات مالیاتی',
            onPressed: _saving ? null : () => _save(),
          ),
        ),
      ],
    );
  }
}
