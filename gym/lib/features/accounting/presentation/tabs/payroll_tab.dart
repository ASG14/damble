import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/accounting_models.dart';
import '../../domain/accounting_repository.dart';
import '../providers/accounting_providers.dart';
import '../widgets/accounting_widgets.dart';

/// حقوق و کمیسیون: تولید دوره، تأیید و پرداخت دسته‌ای
class PayrollTab extends ConsumerWidget {
  const PayrollTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runs = ref.watch(payrollRunsProvider);
    final c = AppColors.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: AppPrimaryButton(
            label: 'تولید حقوق این دوره',
            icon: CupertinoIcons.doc_text,
            onPressed: () => _generate(context, ref),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            'حقوق ثابت از اطلاعات شغلی و کمیسیون مربی از شهریه‌ی کلاس‌هایی که تدریس می‌کند محاسبه می‌شود. پس از پرداخت، برای هر ردیف سند حقوق ثبت می‌شود.',
            style: AppText.caption(context).copyWith(color: c.secondaryLabel),
          ),
        ),
        runs.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CupertinoActivityIndicator()),
          ),
          error: (_, __) => const Center(child: Text('خطا در دریافت دوره‌ها')),
          data: (list) {
            if (list.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Text('هنوز دوره‌ی حقوقی تولید نشده است.',
                    style: AppText.caption(context), textAlign: TextAlign.center),
              );
            }
            return CupertinoListSection.insetGrouped(
              header: const Text('دوره‌ها'),
              children: [
                for (final r in list)
                  CupertinoListTile(
                    onTap: () => showWizardSheet<void>(
                      context,
                      builder: (_) => _RunDetail(run: r),
                    ),
                    title: Text('دوره ${toPersianDigits(r.period)}'),
                    subtitle: Text(
                      '${r.status.label} · ${toPersianDigits('${r.rows.length}')} نفر',
                      style: AppText.caption(context),
                    ),
                    additionalInfo: Text(formatToman(r.totalNet)),
                    trailing: const CupertinoListTileChevron(),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final rows = await ref.read(payrollSourcesProvider.future);
    if (!context.mounted) return;
    if (rows.isEmpty) {
      await showAppMessage(context, 'نیرویی برای محاسبه‌ی حقوق یافت نشد.');
      return;
    }
    final now = DateTime.now();
    final period = '${now.year}/${now.month.toString().padLeft(2, '0')}';
    try {
      await ref.read(accountingRepositoryProvider).createPayrollRun(
            gymId: ref.read(currentGymIdProvider),
            period: period,
            rows: rows,
          );
      ref.invalidate(payrollRunsProvider);
    } on AccountingException catch (e) {
      if (context.mounted) await showAppMessage(context, e.message);
    }
  }
}

class _RunDetail extends ConsumerWidget {
  const _RunDetail({required this.run});

  final PayrollRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    return AccountingSheet(
      title: 'دوره ${toPersianDigits(run.period)}',
      children: [
        CupertinoListSection.insetGrouped(
          header: const Text('خلاصه'),
          children: [
            CupertinoListTile(
              title: Text('وضعیت', style: AppText.caption(context)),
              additionalInfo: Text(run.status.label),
            ),
            CupertinoListTile(
              title: Text('جمع پرداختی خالص', style: AppText.caption(context)),
              additionalInfo: Text(formatToman(run.totalNet)),
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('ردیف‌ها'),
          children: [
            for (final row in run.rows)
              CupertinoListTile(
                title: Text(row.name),
                subtitle: Text(
                  '${row.role} · ثابت ${formatToman(row.fixed)} · کمیسیون ${formatToman(row.commission)}',
                  style: AppText.caption(context),
                ),
                additionalInfo: Text(formatToman(row.net)),
                trailing: row.paid
                    ? Icon(CupertinoIcons.check_mark_circled_solid, color: c.success)
                    : null,
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              if (run.status == PayrollStatus.draft)
                AppPrimaryButton(
                  label: 'تأیید دوره',
                  icon: CupertinoIcons.checkmark_seal,
                  onPressed: () => _run(context, ref, (repo, gymId) =>
                      repo.approvePayroll(gymId: gymId, runId: run.id)),
                ),
              if (run.status == PayrollStatus.approved)
                AppPrimaryButton(
                  label: 'پرداخت دسته‌ای حقوق',
                  icon: CupertinoIcons.creditcard,
                  onPressed: () => _run(context, ref, (repo, gymId) =>
                      repo.payPayroll(gymId: gymId, runId: run.id)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(AccountingRepository repo, String gymId) action,
  ) async {
    try {
      await action(
        ref.read(accountingRepositoryProvider),
        ref.read(currentGymIdProvider),
      );
      ref.invalidate(payrollRunsProvider);
      invalidateAccounting(ref);
      if (context.mounted) Navigator.of(context).pop();
    } on AccountingException catch (e) {
      if (context.mounted) await showAppMessage(context, e.message);
    }
  }
}
