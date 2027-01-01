import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/accounting_repository.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/accounting_models.dart';
import '../providers/accounting_providers.dart';
import '../widgets/accounting_widgets.dart';
import '../wizards/sale_wizard.dart';

/// فروش محصول: کاتالوگ و موجودی، فاکتورهای فروش و ثبت فروش جدید
class SalesTab extends ConsumerWidget {
  const SalesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final entries = ref.watch(allEntriesProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: AppPrimaryButton(
            label: 'فروش جدید (صدور فاکتور)',
            icon: CupertinoIcons.cart_badge_plus,
            onPressed: () => showWizardSheet<bool>(
              context,
              builder: (_) => const SaleWizard(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: AppSecondaryButton(
            label: 'محصول جدید',
            onPressed: () => showWizardSheet<bool>(
              context,
              builder: (_) => const ProductForm(),
            ),
          ),
        ),
        products.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CupertinoActivityIndicator()),
          ),
          error: (_, __) => const Center(child: Text('خطا در دریافت محصولات')),
          data: (list) => Column(
            children: [
              const SectionHeader('محصولات و موجودی'),
              CupertinoListSection.insetGrouped(
                children: [
                  for (final p in list)
                    CupertinoListTile(
                      onTap: () => showWizardSheet<bool>(
                        context,
                        builder: (_) => ProductForm(product: p),
                      ),
                      title: Text(p.name),
                      subtitle: Text(
                        '${p.category} · موجودی ${toPersianDigits('${p.stock}')} · ارزش افزوده ${toPersianDigits('${p.vatRate}')}٪',
                        style: AppText.caption(context),
                      ),
                      additionalInfo: Text(formatToman(p.unitPrice)),
                      trailing: const CupertinoListTileChevron(),
                    ),
                ],
              ),
            ],
          ),
        ),
        entries.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (list) {
            final sales = list.where((e) => e.kind == EntryKind.sale).toList()
              ..sort((a, b) => b.date.compareTo(a.date));
            final recent = sales.take(30).toList();
            return Column(
              children: [
                const SectionHeader('فاکتورهای فروش اخیر'),
                CupertinoListSection.insetGrouped(
                  children: recent.isEmpty
                      ? [
                          CupertinoListTile(
                            title: Text('فروشی ثبت نشده است.',
                                style: AppText.caption(context)),
                          ),
                        ]
                      : [
                          for (final e in recent)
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

/// فرم یک محصول: افزودن یا ویرایش قیمت، موجودی و نرخ ارزش افزوده
class ProductForm extends ConsumerStatefulWidget {
  const ProductForm({super.key, this.product});

  final Product? product;

  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _price;
  late final TextEditingController _vat;
  late final TextEditingController _stock;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _category = TextEditingController(text: p?.category ?? '');
    _price = TextEditingController(text: p == null ? '' : '${p.unitPrice}');
    _vat = TextEditingController(text: '${p?.vatRate ?? kDefaultVatRate}');
    _stock = TextEditingController(text: p == null ? '0' : '${p.stock}');
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _price.dispose();
    _vat.dispose();
    _stock.dispose();
    super.dispose();
  }

  int _int(String s) => int.tryParse(toEnglishDigits(s).trim()) ?? -1;

  Future<void> _save() async {
    final name = _name.text.trim();
    final price = _int(_price.text);
    final vat = _int(_vat.text);
    final stock = _int(_stock.text);
    String? error;
    if (name.length < 2) {
      error = 'نام محصول را وارد کنید.';
    } else if (price <= 0) {
      error = 'قیمت باید بیشتر از صفر باشد.';
    } else if (vat < 0 || vat > 100) {
      error = 'نرخ ارزش افزوده باید بین صفر و ۱۰۰ باشد.';
    } else if (stock < 0) {
      error = 'موجودی نمی‌تواند منفی باشد.';
    }
    if (error != null) {
      await showAppMessage(context, error);
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(accountingRepositoryProvider).saveProduct(
            gymId: ref.read(currentGymIdProvider),
            product: Product(
              id: widget.product?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
              name: name,
              category: _category.text.trim(),
              unitPrice: price,
              vatRate: vat,
              stock: stock,
            ),
          );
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
      title: widget.product == null ? 'محصول جدید' : 'ویرایش محصول',
      step: 0,
      total: 1,
      nextLabel: 'ذخیره',
      onNext: _saving ? null : () => _save(),
      busy: _saving,
      child: CupertinoFormSection.insetGrouped(
        children: [
          CupertinoTextFormFieldRow(
            prefix: const Text('نام'),
            controller: _name,
          ),
          CupertinoTextFormFieldRow(
            prefix: const Text('دسته'),
            controller: _category,
            placeholder: 'مثلاً مکمل',
          ),
          CupertinoTextFormFieldRow(
            prefix: const Text('قیمت (تومان)'),
            controller: _price,
            keyboardType: TextInputType.number,
          ),
          CupertinoTextFormFieldRow(
            prefix: const Text('ارزش افزوده (٪)'),
            controller: _vat,
            keyboardType: TextInputType.number,
          ),
          CupertinoTextFormFieldRow(
            prefix: const Text('موجودی'),
            controller: _stock,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }
}
