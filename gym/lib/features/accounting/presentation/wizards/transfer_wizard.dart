import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/accounting_repository.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/item_picker.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/accounting_models.dart';
import '../providers/accounting_providers.dart';

/// انتقال وجه بین دو حساب (مثلاً از صندوق به بانک)
class TransferWizard extends ConsumerStatefulWidget {
  const TransferWizard({super.key});

  @override
  ConsumerState<TransferWizard> createState() => _TransferWizardState();
}

class _TransferWizardState extends ConsumerState<TransferWizard> {
  FinanceAccount? _from;
  FinanceAccount? _to;
  bool _saving = false;
  final _amount = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick(bool from) async {
    final accounts = ref.read(accountsProvider).valueOrNull ?? const <FinanceAccount>[];
    if (accounts.length < 2) {
      await showAppMessage(context, 'برای انتقال حداقل دو حساب لازم است.');
      return;
    }
    final picked = await showItemPicker<FinanceAccount>(
      context,
      title: from ? 'حساب مبدأ' : 'حساب مقصد',
      items: accounts,
      labelOf: (a) => a.name,
    );
    if (picked != null) {
      setState(() => from ? _from = picked : _to = picked);
    }
  }

  Future<void> _submit() async {
    final amount = int.tryParse(toEnglishDigits(_amount.text).trim()) ?? 0;
    if (_from == null || _to == null) {
      await showAppMessage(context, 'حساب مبدأ و مقصد را انتخاب کنید.');
      return;
    }
    if (amount <= 0) {
      await showAppMessage(context, 'مبلغ باید بیشتر از صفر باشد.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(accountingRepositoryProvider).transfer(
            gymId: ref.read(currentGymIdProvider),
            fromId: _from!.id,
            toId: _to!.id,
            amount: amount,
            note: _note.text.trim(),
          );
      invalidateAccounting(ref);
      if (mounted) Navigator.of(context).pop(true);
    } on AccountingException catch (e) {
      if (mounted) await showAppMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return WizardChrome(
      title: 'انتقال بین حساب‌ها',
      step: 0,
      total: 1,
      nextLabel: 'ثبت انتقال',
      onNext: _saving ? null : () => _submit(),
      busy: _saving,
      child: Column(
        children: [
          CupertinoFormSection.insetGrouped(
            children: [
              CupertinoFormRow(
                prefix: const Text('از'),
                child: GestureDetector(
                  onTap: () => _pick(true),
                  child: Text(_from?.name ?? 'انتخاب کنید',
                      style: AppText.body.copyWith(
                          color: _from == null ? c.secondaryLabel : c.accent)),
                ),
              ),
              CupertinoFormRow(
                prefix: const Text('به'),
                child: GestureDetector(
                  onTap: () => _pick(false),
                  child: Text(_to?.name ?? 'انتخاب کنید',
                      style: AppText.body.copyWith(
                          color: _to == null ? c.secondaryLabel : c.accent)),
                ),
              ),
              CupertinoTextFormFieldRow(
                prefix: const Text('مبلغ (تومان)'),
                controller: _amount,
                keyboardType: TextInputType.number,
              ),
              CupertinoTextFormFieldRow(
                prefix: const Text('یادداشت'),
                controller: _note,
                placeholder: 'اختیاری',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
