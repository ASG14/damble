import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/accounting_models.dart';
import '../providers/accounting_providers.dart';
import '../widgets/accounting_widgets.dart';
import '../wizards/ledger_entry_wizard.dart';
import '../wizards/sale_wizard.dart';

/// خلاصه‌ی مالی، موارد نیازمند توجه و دسترسی سریع
class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final period = ref.watch(reportPeriodProvider);
    final summary = ref.watch(summaryProvider);
    final balances = ref.watch(balancesProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ChoiceChips<AccountingPeriod>(
          options: <(AccountingPeriod?, String)>[
            for (final p in AccountingPeriod.values) (p, p.label),
          ],
          selected: period,
          onChanged: (v) {
            if (v != null) ref.read(reportPeriodProvider.notifier).state = v;
          },
        ),
        const SizedBox(height: 12),
        summary.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CupertinoActivityIndicator()),
          ),
          error: (_, __) => Text('خطا در محاسبه‌ی خلاصه', style: AppText.caption(context)),
          data: (s) {
            final totalCash = (balances.valueOrNull ?? const <String, int>{})
                .values
                .fold<int>(0, (a, b) => a + b);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatGrid(children: [
                  StatTile(
                    icon: CupertinoIcons.arrow_down_circle,
                    label: 'درآمد',
                    value: formatToman(s.revenue),
                  ),
                  StatTile(
                    icon: CupertinoIcons.arrow_up_circle,
                    label: 'هزینه‌ها',
                    value: formatToman(s.expenses),
                    color: c.danger,
                  ),
                  StatTile(
                    icon: CupertinoIcons.person_2,
                    label: 'حقوق',
                    value: formatToman(s.salaries),
                  ),
                  StatTile(
                    icon: CupertinoIcons.chart_bar,
                    label: 'سود خالص',
                    value: formatToman(s.netProfit),
                    color: s.netProfit >= 0 ? c.success : c.danger,
                  ),
                  StatTile(
                    icon: CupertinoIcons.doc_plaintext,
                    label: 'ارزش افزوده قابل پرداخت',
                    value: formatToman(s.vatPayable),
                  ),
                  StatTile(
                    icon: CupertinoIcons.clock,
                    label: 'مطالبات معوق',
                    value: formatToman(s.receivable),
                    color: c.warning,
                  ),
                  StatTile(
                    icon: CupertinoIcons.creditcard,
                    label: 'موجودی کل حساب‌ها',
                    value: formatToman(totalCash),
                  ),
                ]),
                const SectionHeader('نیازمند توجه'),
                CupertinoListSection.insetGrouped(
                  children: [
                    if (s.pendingTax > 0)
                      CupertinoListTile(
                        leading: Icon(CupertinoIcons.exclamationmark_circle,
                            color: c.warning),
                        title: Text(
                            '${toPersianDigits('${s.pendingTax}')} فاکتور منتظر ارسال به سامانه‌ی مودیان'),
                      ),
                    if (s.rejectedTax > 0)
                      CupertinoListTile(
                        leading: Icon(CupertinoIcons.xmark_octagon, color: c.danger),
                        title: Text(
                            '${toPersianDigits('${s.rejectedTax}')} فاکتور رد شده در سامانه‌ی مودیان'),
                      ),
                    if (s.receivable > 0)
                      CupertinoListTile(
                        leading: Icon(CupertinoIcons.person_crop_circle_badge_exclam,
                            color: c.warning),
                        title: Text(
                            'مطالبات معوق: ${formatToman(s.receivable)}'),
                      ),
                    if (s.pendingTax == 0 && s.rejectedTax == 0 && s.receivable == 0)
                      CupertinoListTile(
                        leading: Icon(CupertinoIcons.check_mark_circled, color: c.success),
                        title: const Text('موردی برای بررسی وجود ندارد.'),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
        const SectionHeader('دسترسی سریع'),
        Row(
          children: [
            Expanded(
              child: AppPrimaryButton(
                label: 'سند دریافت / پرداخت',
                icon: CupertinoIcons.add,
                onPressed: () => showWizardSheet<bool>(
                  context,
                  builder: (_) => const LedgerEntryWizard(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: AppPrimaryButton(
                label: 'فروش جدید',
                icon: CupertinoIcons.cart,
                onPressed: () => showWizardSheet<bool>(
                  context,
                  builder: (_) => const SaleWizard(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
