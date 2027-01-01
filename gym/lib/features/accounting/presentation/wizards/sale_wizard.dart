import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/accounting_repository.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/accounting_models.dart';
import '../providers/accounting_providers.dart';
import '../widgets/accounting_widgets.dart';

/// فروش محصول و صدور فاکتور در سه مرحله: انتخاب کالا، پرداخت، بررسی.
/// با ثبت، موجودی کالاها کم می‌شود و فاکتور برای مودیان منتظر ارسال می‌ماند.
class SaleWizard extends ConsumerStatefulWidget {
  const SaleWizard({super.key});

  @override
  ConsumerState<SaleWizard> createState() => _SaleWizardState();
}

class _SaleWizardState extends ConsumerState<SaleWizard> {
  int _step = 0;
  bool _saving = false;
  final Map<String, int> _qty = {};

  final _buyer = TextEditingController();
  PayMethod _method = PayMethod.pos;
  String? _accountId;
  EntryStatus _status = EntryStatus.paid;

  @override
  void dispose() {
    _buyer.dispose();
    super.dispose();
  }

  List<Product> get _products => ref.read(productsProvider).valueOrNull ?? const [];

  List<({Product product, int qty})> get _selected => [
        for (final p in _products)
          if ((_qty[p.id] ?? 0) > 0) (product: p, qty: _qty[p.id]!),
      ];

  String? _validateStep(int step) {
    if (step == 0) {
      if (_selected.isEmpty) return 'حداقل یک کالا انتخاب کنید.';
      return null;
    }
    if (step == 1) {
      final accounts = ref.read(accountsProvider).valueOrNull ?? const [];
      if (accounts.isEmpty) return 'حسابی برای دریافت وجه وجود ندارد.';
    }
    return null;
  }

  Future<void> _next() async {
    final error = _validateStep(_step);
    if (error != null) {
      await showAppMessage(context, error);
      return;
    }
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    await _save();
  }

  Future<void> _save() async {
    final selected = _selected;
    final accounts = ref.read(accountsProvider).valueOrNull ?? const [];
    final accountId = _accountId ?? accounts.first.id;
    final names = selected.map((s) => s.product.name).toList();
    final title = names.length == 1 ? names.first : '${names.first} و ${names.length - 1} کالای دیگر';
    final buyer = _buyer.text.trim();

    setState(() => _saving = true);
    try {
      final repo = ref.read(accountingRepositoryProvider);
      final gymId = ref.read(currentGymIdProvider);
      await repo.addEntry(
        gymId: gymId,
        entry: LedgerEntry(
          id: '',
          serial: '',
          kind: EntryKind.sale,
          date: DateTime.now(),
          title: title,
          counterparty: buyer.isEmpty ? null : buyer,
          lines: [
            for (final s in selected)
              EntryLine(
                description: s.product.name,
                quantity: s.qty,
                unitPrice: s.product.unitPrice,
                vatRate: s.product.vatRate,
              ),
          ],
          method: _method,
          accountId: accountId,
          status: _status,
        ),
      );
      // کاهش موجودی
      for (final s in selected) {
        final p = s.product;
        await repo.saveProduct(
          gymId: gymId,
          product: Product(
            id: p.id,
            name: p.name,
            category: p.category,
            unitPrice: p.unitPrice,
            vatRate: p.vatRate,
            stock: p.stock - s.qty,
          ),
        );
      }
      invalidateAccounting(ref);
      ref.invalidate(productsProvider);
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
      title: 'فروش جدید',
      step: _step,
      total: 3,
      nextLabel: _step == 2 ? 'صدور فاکتور' : 'بعدی',
      onNext: _saving ? null : () => _next(),
      onBack: _step == 0 ? null : () => setState(() => _step--),
      busy: _saving,
      child: switch (_step) {
        0 => _productsStep(),
        1 => _paymentStep(),
        _ => _reviewStep(),
      },
    );
  }

  Widget _productsStep() {
    final products = ref.watch(productsProvider);
    final c = AppColors.of(context);
    return products.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CupertinoActivityIndicator()),
      ),
      error: (_, __) => const Center(child: Text('خطا در دریافت محصولات')),
      data: (list) => CupertinoListSection.insetGrouped(
        header: const Text('انتخاب کالا'),
        footer: const Text('تعداد هر کالا را تنظیم کنید.'),
        children: [
          for (final p in list)
            CupertinoListTile(
              title: Text(p.name),
              subtitle: Text(
                '${formatToman(p.unitPrice)} · موجودی ${toPersianDigits('${p.stock}')}',
                style: AppText.caption(context),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    onPressed: (_qty[p.id] ?? 0) > 0
                        ? () => setState(() => _qty[p.id] = (_qty[p.id] ?? 0) - 1)
                        : null,
                    child: const Icon(CupertinoIcons.minus_circle),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text(
                      toPersianDigits('${_qty[p.id] ?? 0}'),
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(color: c.label),
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    onPressed: (_qty[p.id] ?? 0) < p.stock
                        ? () => setState(() => _qty[p.id] = (_qty[p.id] ?? 0) + 1)
                        : null,
                    child: const Icon(CupertinoIcons.add_circled),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _paymentStep() {
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const <FinanceAccount>[];
    return Column(
      children: [
        CupertinoFormSection.insetGrouped(
          header: const Text('خریدار'),
          children: [
            CupertinoTextFormFieldRow(
              prefix: const Text('نام'),
              controller: _buyer,
              placeholder: 'اختیاری',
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
          header: const Text('حساب دریافت'),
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
          header: const Text('وضعیت پرداخت'),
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
                    child: Text('پرداخت شد'),
                  ),
                  EntryStatus.pending: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('بدهکار'),
                  ),
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _reviewStep() {
    final selected = _selected;
    var subtotal = 0;
    var vat = 0;
    for (final s in selected) {
      final line = EntryLine(
        description: s.product.name,
        quantity: s.qty,
        unitPrice: s.product.unitPrice,
        vatRate: s.product.vatRate,
      );
      subtotal += line.subtotal;
      vat += line.vat;
    }
    return Column(
      children: [
        CupertinoListSection.insetGrouped(
          header: const Text('اقلام فاکتور'),
          children: [
            for (final s in selected)
              CupertinoListTile(
                title: Text(s.product.name),
                subtitle: Text(
                  '${toPersianDigits('${s.qty}')} عدد × ${formatToman(s.product.unitPrice)}',
                  style: AppText.caption(context),
                ),
                additionalInfo: Text(formatToman(s.qty * s.product.unitPrice)),
              ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('جمع'),
          footer: const Text(
              'فاکتور با شماره سریال صادر و برای سامانه‌ی مودیان در صف ارسال قرار می‌گیرد.'),
          children: [
            CupertinoListTile(
              title: Text('جمع بدون ارزش افزوده', style: AppText.caption(context)),
              additionalInfo: Text(formatToman(subtotal)),
            ),
            CupertinoListTile(
              title: Text('ارزش افزوده', style: AppText.caption(context)),
              additionalInfo: Text(formatToman(vat)),
            ),
            CupertinoListTile(
              title: const Text('مبلغ قابل پرداخت'),
              additionalInfo: Text(
                formatToman(subtotal + vat),
                style: AppText.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
