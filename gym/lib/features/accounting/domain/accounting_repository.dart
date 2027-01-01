import 'accounting_models.dart';

/// قرارداد لایه‌ی داده‌ی حسابداری. پیاده‌سازی فعلی mock است و بعداً به API وصل می‌شود.
abstract interface class AccountingRepository {
  Future<List<FinanceAccount>> accounts({required String gymId});

  Future<List<LedgerEntry>> entries({
    required String gymId,
    required LedgerFilter filter,
    required DateTime now,
  });

  /// سند جدید ثبت می‌کند و شماره سریال را خودش می‌دهد.
  Future<LedgerEntry> addEntry({required String gymId, required LedgerEntry entry});

  /// برگشت وجه با ثبت سند معکوس؛ سند اصلی حذف نمی‌شود.
  Future<void> refund({required String gymId, required String entryId});

  /// ارسال موفق فاکتور به سامانه‌ی مودیان
  Future<void> sendToTaxAuthority({required String gymId, required String entryId});

  Future<void> transfer({
    required String gymId,
    required String fromId,
    required String toId,
    required int amount,
    required String note,
  });

  Future<List<Product>> products({required String gymId});
  Future<void> saveProduct({required String gymId, required Product product});

  Future<List<PayrollRun>> payrollRuns({required String gymId});
  Future<PayrollRun> createPayrollRun({
    required String gymId,
    required String period,
    required List<PayrollRow> rows,
  });
  Future<void> approvePayroll({required String gymId, required String runId});

  /// پرداخت دسته‌ای حقوق؛ برای هر ردیف یک سند حقوق ثبت می‌کند.
  Future<void> payPayroll({required String gymId, required String runId});

  Future<TaxSettings> taxSettings({required String gymId});
  Future<void> saveTaxSettings({required String gymId, required TaxSettings settings});

  Future<List<SettlementItem>> settlements({required String gymId});

  /// تطبیق خودکار تسویه‌ها با سندهای پوز و درگاه با مبلغ یکسان. تعداد تطبیق‌ها را برمی‌گرداند.
  Future<int> autoMatchSettlements({required String gymId});
}

final class AccountingException implements Exception {
  const AccountingException(this.message);
  final String message;

  @override
  String toString() => message;
}
