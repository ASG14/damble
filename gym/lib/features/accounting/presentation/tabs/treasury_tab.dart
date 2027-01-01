import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/date/jalali.dart';
import '../../domain/accounting_repository.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../providers/accounting_providers.dart';
import '../widgets/accounting_widgets.dart';
import '../wizards/transfer_wizard.dart';

/// بانک و صندوق: موجودی حساب‌ها، انتقال بین حساب‌ها و تطبیق تسویه‌های درگاه و کارت‌خوان
class TreasuryTab extends ConsumerWidget {
  const TreasuryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final accounts = ref.watch(accountsProvider);
    final balances = ref.watch(balancesProvider);
    final settlements = ref.watch(settlementsProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: AppPrimaryButton(
            label: 'انتقال بین حساب‌ها',
            icon: CupertinoIcons.arrow_right_arrow_left,
            onPressed: () => showWizardSheet<bool>(
              context,
              builder: (_) => const TransferWizard(),
            ),
          ),
        ),
        accounts.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CupertinoActivityIndicator()),
          ),
          error: (_, __) => const Center(child: Text('خطا در دریافت حساب‌ها')),
          data: (list) => CupertinoListSection.insetGrouped(
            header: const Text('موجودی حساب‌ها'),
            children: [
              for (final a in list)
                CupertinoListTile(
                  title: Text(a.name),
                  subtitle: Text(a.kind.label, style: AppText.caption(context)),
                  additionalInfo: Text(
                    formatToman(balances.valueOrNull?[a.id] ?? a.openingBalance),
                    style: AppText.body.copyWith(
                      color: (balances.valueOrNull?[a.id] ?? 0) < 0 ? c.danger : c.label,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        settlements.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (list) {
            final unmatched = list.where((s) => !s.matched).length;
            return Column(
              children: [
                const SectionHeader('تطبیق تسویه‌ها'),
                CupertinoListSection.insetGrouped(
                  footer: Text(unmatched == 0
                      ? 'همه‌ی تسویه‌ها با سندها تطبیق داده شده‌اند.'
                      : '${toPersianDigits('$unmatched')} تسویه بدون سند متناظر است.'),
                  children: [
                    for (final s in list)
                      CupertinoListTile(
                        title: Text(s.source),
                        subtitle: Text(
                          formatJalaliLong(s.date),
                          style: AppText.caption(context),
                        ),
                        additionalInfo: Text(formatToman(s.amount)),
                        trailing: StatusPill(
                          label: s.matched ? 'تطبیق شد' : 'مغایرت',
                          color: s.matched ? c.success : c.warning,
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppSecondaryButton(
                    label: 'تطبیق خودکار',
                    onPressed: unmatched == 0
                        ? null
                        : () => _autoMatch(context, ref),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _autoMatch(BuildContext context, WidgetRef ref) async {
    try {
      final count = await ref
          .read(accountingRepositoryProvider)
          .autoMatchSettlements(gymId: ref.read(currentGymIdProvider));
      ref.invalidate(settlementsProvider);
      if (context.mounted) {
        await showAppMessage(
          context,
          count == 0
              ? 'سند متناظری برای تطبیق پیدا نشد.'
              : '${toPersianDigits('$count')} تسویه با سند تطبیق داده شد.',
        );
      }
    } on AccountingException catch (e) {
      if (context.mounted) await showAppMessage(context, e.message);
    }
  }
}
