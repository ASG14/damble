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

/// فهرست سندها با فیلتر بازه، نوع، روش پرداخت و جستجو
class LedgerTab extends ConsumerWidget {
  const LedgerTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(ledgerFilterProvider);
    final notifier = ref.read(ledgerFilterProvider.notifier);
    final entries = ref.watch(ledgerEntriesProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      children: [
        ChoiceChips<AccountingPeriod>(
          options: <(AccountingPeriod?, String)>[
            for (final p in AccountingPeriod.values) (p, p.label),
          ],
          selected: filter.period,
          onChanged: (v) {
            if (v != null) notifier.state = filter.copy(period: v);
          },
        ),
        const SizedBox(height: 8),
        ChoiceChips<EntryKind>(
          options: <(EntryKind?, String)>[
            (null, 'همه انواع'),
            for (final k in const [
              EntryKind.tuition,
              EntryKind.sale,
              EntryKind.expense,
              EntryKind.salary,
              EntryKind.refund,
            ])
              (k, k.label),
          ],
          selected: filter.kind,
          onChanged: (v) => notifier.state = filter.copy(kind: v, clearKind: v == null),
        ),
        const SizedBox(height: 8),
        ChoiceChips<PayMethod>(
          options: <(PayMethod?, String)>[
            (null, 'همه روش‌ها'),
            for (final m in PayMethod.values) (m, m.label),
          ],
          selected: filter.method,
          onChanged: (v) =>
              notifier.state = filter.copy(method: v, clearMethod: v == null),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: CupertinoSearchTextField(
            placeholder: 'جستجوی شماره سند، عنوان یا طرف حساب',
            onChanged: (v) => notifier.state = filter.copy(query: v),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: AppPrimaryButton(
            label: 'ثبت سند دریافت / پرداخت',
            icon: CupertinoIcons.add,
            onPressed: () => showWizardSheet<bool>(
              context,
              builder: (_) => const LedgerEntryWizard(),
            ),
          ),
        ),
        entries.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CupertinoActivityIndicator()),
          ),
          error: (_, __) => const Center(child: Text('خطا در دریافت سندها')),
          data: (list) {
            if (list.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'سندی با این فیلتر یافت نشد.',
                  style: AppText.caption(context),
                  textAlign: TextAlign.center,
                ),
              );
            }
            var balance = 0;
            for (final e in list) {
              if (e.kind == EntryKind.transfer) continue;
              balance += e.kind.isIncome ? e.total : -e.total;
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${toPersianDigits('${list.length}')} سند',
                          style: AppText.caption(context)),
                      Text('برآیند: ${formatToman(balance)}',
                          style: AppText.caption(context)),
                    ],
                  ),
                ),
                CupertinoListSection.insetGrouped(
                  children: [
                    for (final e in list)
                      EntryTile(
                        entry: e,
                        onTap: () => showEntryDetail(context, ref, e),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
