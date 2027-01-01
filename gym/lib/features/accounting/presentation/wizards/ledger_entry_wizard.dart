import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/accounting_repository.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/item_picker.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../../classes/domain/gym_class.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../domain/accounting_models.dart';
import '../providers/accounting_providers.dart';
import '../widgets/accounting_widgets.dart';

/// ثبت سند دریافت شهریه یا پرداخت هزینه در دو مرحله.
class LedgerEntryWizard extends ConsumerStatefulWidget {
  const LedgerEntryWizard({super.key});

  @override
  ConsumerState<LedgerEntryWizard> createState() => _LedgerEntryWizardState();
}

class _LedgerEntryWizardState extends ConsumerState<LedgerEntryWizard> {
  int _step = 0;
  bool _saving = false;

  EntryKind _kind = EntryKind.tuition;
  PayMethod _method = PayMethod.cash;
  String? _accountId;
  EntryStatus _status = EntryStatus.paid;
  String? _classId;
  GymClass? _classRef;

  final _title = TextEditingController();
  final _counterparty = TextEditingController();
  final _amount = TextEditingController();
  final _vat = TextEditingController(text: '$kDefaultVatRate');

  @override
  void dispose() {
    _title.dispose();
    _counterparty.dispose();
    _amount.dispose();
    _vat.dispose();
    super.dispose();
  }

  int _int(String s) => int.tryParse(toEnglishDigits(s).trim()) ?? -1;

  String? _validateStep(int step) {
    if (step == 0) {
      final accounts = ref.read(accountsProvider).valueOrNull ?? const [];
      if (_accountId == null && accounts.isNotEmpty) return null;
      return accounts.isEmpty ? 'حسابی برای ثبت سند وجود ندارد.' : null;
    }
    if (_title.text.trim().length < 2) return 'عنوان سند را وارد کنید.';
    if (_int(_amount.text) <= 0) return 'مبلغ باید بیشتر از صفر باشد.';
    final vat = _int(_vat.text);
    if (vat < 0 || vat > 100) return 'نرخ ارزش افزوده باید بین صفر و ۱۰۰ باشد.';
    if (_kind == EntryKind.tuition && _classId == null) {
      return 'کلاس مربوط به شهریه را انتخاب کنید.';
    }
    return null;
  }

  Future<void> _next() async {
    final error = _validateStep(_step);
    if (error != null) {
      await showAppMessage(context, error);
      return;
    }
    if (_step == 0) {
      setState(() => _step = 1);
      return;
    }
    await _save();
  }

  Future<void> _save() async {
    final accounts = ref.read(accountsProvider).valueOrNull ?? const [];
    final accountId = _accountId ?? accounts.first.id;
    final cp = _counterparty.text.trim();
    setState(() => _saving = true);
    try {
      await ref.read(accountingRepositoryProvider).addEntry(
            gymId: ref.read(currentGymIdProvider),
            entry: LedgerEntry(
              id: '',
              serial: '',
              kind: _kind,
              date: DateTime.now(),
              title: _title.text.trim(),
              lines: [
                EntryLine(
                  description: _title.text.trim(),
                  quantity: 1,
                  unitPrice: _int(_amount.text),
                  vatRate: _int(_vat.text),
                ),
              ],
              method: _method,
              accountId: accountId,
              status: _status,
              counterparty: cp.isEmpty ? null : cp,
              classId: _kind == EntryKind.tuition ? _classId : null,
            ),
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
    return WizardChrome(
      title: 'ثبت سند',
      step: _step,
      total: 2,
      nextLabel: _step == 1 ? 'ثبت سند' : 'بعدی',
      onNext: _saving ? null : () => _next(),
      onBack: _step == 0 ? null : () => setState(() => _step = 0),
      busy: _saving,
      child: _step == 0 ? _typeStep() : _detailStep(),
    );
  }

  Widget _typeStep() {
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const <FinanceAccount>[];
    return Column(
      children: [
        CupertinoFormSection.insetGrouped(
          header: const Text('نوع سند'),
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s3),
              child: CupertinoSlidingSegmentedControl<EntryKind>(
                groupValue: _kind,
                onValueChanged: (v) {
                  if (v != null) setState(() => _kind = v);
                },
                children: const {
                  EntryKind.tuition: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('دریافت شهریه'),
                  ),
                  EntryKind.expense: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('پرداخت هزینه'),
                  ),
                },
              ),
            ),
          ],
        ),
        CupertinoFormSection.insetGrouped(
          header: const Text('روش پرداخت'),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
              child: ChoiceChips<PayMethod>(
                options: <(PayMethod?, String)>[
                  for (final m in PayMethod.values) (m, m.label),
                ],
                selected: _method,
                onChanged: (v) {
                  if (v != null) setState(() => _method = v);
                },
              ),
            ),
          ],
        ),
        CupertinoFormSection.insetGrouped(
          header: const Text('حساب'),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
              child: ChoiceChips<String>(
                options: <(String?, String)>[
                  for (final a in accounts) (a.id, a.name),
                ],
                selected: _accountId ?? (accounts.isEmpty ? null : accounts.first.id),
                onChanged: (v) => setState(() => _accountId = v),
              ),
            ),
          ],
        ),
        CupertinoFormSection.insetGrouped(
          header: const Text('وضعیت'),
          footer: const Text('سند معوق به‌عنوان مطالبه ثبت می‌شود و تا پرداخت روی موجودی اثر ندارد.'),
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s3),
              child: CupertinoSlidingSegmentedControl<EntryStatus>(
                groupValue: _status,
                onValueChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
                children: const {
                  EntryStatus.paid: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('پرداخت‌شده'),
                  ),
                  EntryStatus.pending: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('معوق'),
                  ),
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _detailStep() {
    final classes = ref.watch(classesProvider).valueOrNull ?? const <GymClass>[];
    final amount = _int(_amount.text);
    final vat = _int(_vat.text);
    final total = amount > 0 && vat >= 0 ? amount + amount * vat ~/ 100 : 0;
    return Column(
      children: [
        CupertinoFormSection.insetGrouped(
          header: Text(_kind.label),
          children: [
            CupertinoTextFormFieldRow(
              prefix: const Text('عنوان'),
              controller: _title,
              placeholder: _kind == EntryKind.tuition ? 'مثلاً شهریه‌ی مهر' : 'مثلاً قبض برق',
            ),
            CupertinoTextFormFieldRow(
              prefix: const Text('طرف حساب'),
              controller: _counterparty,
              placeholder: 'اختیاری',
            ),
            CupertinoTextFormFieldRow(
              prefix: const Text('مبلغ (تومان)'),
              controller: _amount,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            CupertinoTextFormFieldRow(
              prefix: const Text('ارزش افزوده (٪)'),
              controller: _vat,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            if (_kind == EntryKind.tuition)
              CupertinoFormRow(
                prefix: const Text('کلاس'),
                child: GestureDetector(
                  onTap: () async {
                    if (classes.isEmpty) {
                      await showAppMessage(context, 'کلاسی برای انتخاب وجود ندارد.');
                      return;
                    }
                    final picked = await showItemPicker<GymClass>(
                      context,
                      title: 'انتخاب کلاس',
                      items: classes,
                      labelOf: (g) => g.title,
                    );
                    if (picked != null) {
                      setState(() {
                        _classRef = picked;
                        _classId = picked.id;
                      });
                    }
                  },
                  child: Text(
                    _classRef?.title ?? 'انتخاب کنید',
                    style: AppText.body.copyWith(
                      color: _classRef == null
                          ? AppColors.of(context).secondaryLabel
                          : AppColors.of(context).accent,
                    ),
                  ),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            'جمع کل با ارزش افزوده: ${formatToman(total)}',
            style: AppText.heading,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
