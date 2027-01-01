import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/accounting_repository.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/session/session.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/accounting_models.dart';
import '../providers/accounting_providers.dart';

/// انتخاب تکی از بین گزینه‌ها به‌صورت چیپ افقی. مقدار null یعنی «همه».
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<(T?, String)> options;
  final T? selected;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (value, label) = options[i];
          final isSelected = value == selected;
          return CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: Size.zero,
            borderRadius: BorderRadius.circular(20),
            color: isSelected ? c.accent : c.fill,
            onPressed: () => onChanged(value),
            child: Text(
              label,
              style: AppText.body.copyWith(
                fontSize: 13,
                color: isSelected ? c.onAccent : c.label,
              ),
            ),
          );
        },
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Text(
          label,
          style: AppText.caption(context)
              .copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      );
}

/// شبکه‌ی کارت‌های آماری: در دسکتاپ چند ستون و در موبایل دو ستون، پر کردن سطری.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children, this.wideCount = 4});

  final List<Widget> children;
  final int wideCount;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final wide = constraints.maxWidth >= 720;
          final n = wide ? wideCount : 2;
          final width = (constraints.maxWidth - gap * (n - 1)) / n;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [for (final c in children) SizedBox(width: width, child: c)],
          );
        },
      );
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color ?? c.accent, size: 22),
          const SizedBox(height: AppSpacing.s3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(value,
                style: AppText.heading.copyWith(color: color ?? c.label)),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(label, style: AppText.caption(context)),
        ],
      ),
    );
  }
}

/// بخش خلاصه‌ی بالای فهرست‌ها
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(text, style: AppText.heading),
      );
}

/// قاب مشترک جزئیات در پاپ‌آپ: نوار بالا با دکمه‌ی بستن و محتوای اسکرول‌شونده.
class AccountingSheet extends StatelessWidget {
  const AccountingSheet({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('بستن'),
          ),
          middle: Text(title),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            children: children,
          ),
        ),
      );
}

/// رنگ مبلغ: ورودی سبز، خروجی قرمز، انتقال خنثی
Color entryAmountColor(AppPalette c, LedgerEntry e) {
  if (e.kind == EntryKind.transfer) return c.secondaryLabel;
  return e.kind.isIncome ? c.success : c.danger;
}

String signedAmount(LedgerEntry e) {
  if (e.kind == EntryKind.transfer) return formatToman(e.total);
  final sign = e.kind.isIncome ? '+' : '−';
  return '$sign ${formatToman(e.total)}';
}

Color statusColor(AppPalette c, EntryStatus s) => switch (s) {
      EntryStatus.paid => c.success,
      EntryStatus.pending => c.warning,
      EntryStatus.refunded => c.secondaryLabel,
    };

Color taxColor(AppPalette c, TaxStatus s) => switch (s) {
      TaxStatus.accepted => c.success,
      TaxStatus.pending => c.warning,
      TaxStatus.rejected => c.danger,
    };

/// ردیف فهرست یک سند. برای فهرست سندها و فروش استفاده می‌شود.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, required this.onTap});

  final LedgerEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final e = entry;
    return CupertinoListTile(
      onTap: onTap,
      title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${e.serial} · ${formatJalaliLong(e.date)} · ${e.method.label}',
            style: AppText.caption(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s1),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              StatusPill(
                  label: e.status.label, color: statusColor(c, e.status)),
              if (e.taxStatus != null)
                StatusPill(
                    label: 'مودیان: ${e.taxStatus!.label}',
                    color: taxColor(c, e.taxStatus!)),
            ],
          ),
        ],
      ),
      additionalInfo: Text(
        signedAmount(e),
        style: AppText.body.copyWith(
          color: entryAmountColor(c, e),
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      trailing: const CupertinoListTileChevron(),
    );
  }
}

/// جزئیات سند با اقلام، مالیات و اقدامات (برگشت وجه، ارسال به مودیان)
Future<void> showEntryDetail(
  BuildContext context,
  WidgetRef ref,
  LedgerEntry entry,
) {
  return showWizardSheet<void>(
    context,
    builder: (_) => _EntryDetail(entry: entry),
  );
}

class _EntryDetail extends ConsumerWidget {
  const _EntryDetail({required this.entry});

  final LedgerEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = entry;
    final c = AppColors.of(context);
    final canRefund = e.kind.isIncome && e.status == EntryStatus.paid;
    final canSendTax = e.taxStatus == TaxStatus.pending ||
        e.taxStatus == TaxStatus.rejected;

    return AccountingSheet(
      title: 'جزئیات سند',
      children: [
        CupertinoListSection.insetGrouped(
          header: Text(e.serial),
          children: [
            CupertinoListTile(
              title: Text(e.title),
              additionalInfo: Text(
                signedAmount(e),
                style: AppText.body.copyWith(
                    color: entryAmountColor(c, e), fontWeight: FontWeight.w600),
              ),
            ),
            CupertinoListTile(
              title: Text('تاریخ', style: AppText.caption(context)),
              additionalInfo: Text(formatJalaliLong(e.date)),
            ),
            CupertinoListTile(
              title: Text('روش پرداخت', style: AppText.caption(context)),
              additionalInfo: Text(e.method.label),
            ),
            if (e.counterparty != null)
              CupertinoListTile(
                title: Text('طرف حساب', style: AppText.caption(context)),
                additionalInfo: Text(e.counterparty!),
              ),
            CupertinoListTile(
              title: Text('وضعیت', style: AppText.caption(context)),
              additionalInfo: Text(e.status.label),
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('اقلام'),
          children: [
            for (final l in e.lines)
              CupertinoListTile(
                title: Text(l.description),
                subtitle: Text(
                  '${toPersianDigits('${l.quantity}')} × ${formatToman(l.unitPrice)} · ارزش افزوده ${toPersianDigits('${l.vatRate}')}٪',
                  style: AppText.caption(context),
                ),
                additionalInfo: Text(formatToman(l.subtotal + l.vat)),
              ),
            CupertinoListTile(
              title: Text('جمع بدون ارزش افزوده', style: AppText.caption(context)),
              additionalInfo: Text(formatToman(e.subtotal)),
            ),
            CupertinoListTile(
              title: Text('ارزش افزوده', style: AppText.caption(context)),
              additionalInfo: Text(formatToman(e.vat)),
            ),
            CupertinoListTile(
              title: const Text('جمع کل'),
              additionalInfo: Text(formatToman(e.total),
                  style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        if (e.taxStatus != null)
          CupertinoListSection.insetGrouped(
            header: const Text('سامانه‌ی مودیان'),
            footer: Text(e.taxReference == null
                ? 'شماره پیگیری هنوز دریافت نشده است.'
                : 'شماره پیگیری: ${e.taxReference}'),
            children: [
              CupertinoListTile(
                title: Text('وضعیت', style: AppText.caption(context)),
                additionalInfo: Text(e.taxStatus!.label,
                    style: TextStyle(color: taxColor(c, e.taxStatus!))),
              ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              if (canSendTax)
                AppPrimaryButton(
                  label: 'ارسال به سامانه‌ی مودیان',
                  icon: CupertinoIcons.paperplane,
                  onPressed: () async {
                    try {
                      await ref
                          .read(accountingRepositoryProvider)
                          .sendToTaxAuthority(
                            gymId: ref.read(currentGymIdProvider),
                            entryId: e.id,
                          );
                      invalidateAccounting(ref);
                      if (context.mounted) Navigator.of(context).pop();
                    } on AccountingException catch (err) {
                      if (context.mounted) await showAppMessage(context, err.message);
                    }
                  },
                ),
              if (canRefund) ...[
                const SizedBox(height: AppSpacing.s3),
                AppSecondaryButton(
                  label: 'برگشت وجه (سند معکوس)',
                  onPressed: () async {
                    final ok = await showCupertinoDialog<bool>(
                      context: context,
                      builder: (ctx) => CupertinoAlertDialog(
                        title: const Text('برگشت وجه'),
                        content: const Text(
                            'برای این سند سند معکوس ثبت می‌شود. سند اصلی حذف نمی‌شود.'),
                        actions: [
                          CupertinoDialogAction(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('انصراف'),
                          ),
                          CupertinoDialogAction(
                            isDestructiveAction: true,
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('ثبت برگشت'),
                          ),
                        ],
                      ),
                    );
                    if (ok != true) return;
                    try {
                      await ref.read(accountingRepositoryProvider).refund(
                            gymId: ref.read(currentGymIdProvider),
                            entryId: e.id,
                          );
                      invalidateAccounting(ref);
                      if (context.mounted) Navigator.of(context).pop();
                    } on AccountingException catch (err) {
                      if (context.mounted) await showAppMessage(context, err.message);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
