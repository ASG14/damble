/// نرخ پیش‌فرض ارزش افزوده (درصد). در تنظیمات مالیاتی قابل تغییر است.
const kDefaultVatRate = 9;

enum EntryKind {
  tuition('شهریه', true),
  sale('فروش', true),
  expense('هزینه', false),
  salary('حقوق', false),
  refund('برگشت وجه', false),
  transfer('انتقال', false);

  const EntryKind(this.label, this.isIncome);
  final String label;
  final bool isIncome;
}

enum PayMethod {
  cash('نقدی'),
  pos('کارت‌خوان'),
  online('درگاه آنلاین'),
  transfer('کارت به کارت'),
  wallet('کیف پول');

  const PayMethod(this.label);
  final String label;
}

enum EntryStatus {
  paid('پرداخت‌شده'),
  pending('معوق'),
  refunded('برگشت‌خورده');

  const EntryStatus(this.label);
  final String label;
}

/// وضعیت ارسال فاکتور به سامانه‌ی مودیان مالیاتی
enum TaxStatus {
  pending('منتظر ارسال'),
  accepted('تأیید مودیان'),
  rejected('رد شده');

  const TaxStatus(this.label);
  final String label;
}

enum AccountKind {
  cash('صندوق'),
  bank('حساب بانکی'),
  pos('کارت‌خوان'),
  gateway('درگاه');

  const AccountKind(this.label);
  final String label;
}

enum AccountingPeriod {
  today('امروز'),
  month('این ماه'),
  fiscalYear('سال جاری');

  const AccountingPeriod(this.label);
  final String label;
}

enum PayrollStatus {
  draft('پیش‌نویس'),
  approved('تأییدشده'),
  paid('پرداخت‌شده');

  const PayrollStatus(this.label);
  final String label;
}

/// یک ردیف فاکتور: کالا یا خدمت
final class EntryLine {
  const EntryLine({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.vatRate,
  });

  final String description;
  final int quantity;

  /// قیمت واحد بدون ارزش افزوده (تومان)
  final int unitPrice;

  /// نرخ ارزش افزوده (درصد)
  final int vatRate;

  int get subtotal => quantity * unitPrice;
  int get vat => (subtotal * vatRate / 100).round();
}

/// سند مالی. همه‌ی دریافت‌ها، پرداخت‌ها، فروش‌ها، حقوق و انتقال‌ها با این مدل ثبت می‌شوند.
final class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.serial,
    required this.kind,
    required this.date,
    required this.title,
    required this.lines,
    required this.method,
    required this.accountId,
    required this.status,
    this.counterparty,
    this.classId,
    this.toAccountId,
    this.taxStatus,
    this.taxReference,
    this.note = '',
  });

  final String id;
  final String serial;
  final EntryKind kind;
  final DateTime date;
  final String title;
  final List<EntryLine> lines;
  final PayMethod method;

  /// حسابی که پول از آن یا به آن منتقل می‌شود
  final String accountId;
  final EntryStatus status;
  final String? counterparty;
  final String? classId;

  /// فقط برای انتقال: حساب مقصد
  final String? toAccountId;

  /// فقط برای اسناد دارای فاکتور مالیاتی
  final TaxStatus? taxStatus;
  final String? taxReference;
  final String note;

  int get subtotal => lines.fold(0, (sum, l) => sum + l.subtotal);
  int get vat => lines.fold(0, (sum, l) => sum + l.vat);
  int get total => subtotal + vat;

  /// سند پرداخت‌شده یا برگشت‌خورده روی موجودی اثر دارد
  bool get isCashPaid => status != EntryStatus.pending;

  /// اثر سند روی موجودی حساب (انتقال جداگانه محاسبه می‌شود)
  int get cashEffect => kind.isIncome ? total : -total;

  LedgerEntry copyWith({
    String? serial,
    EntryStatus? status,
    TaxStatus? taxStatus,
    String? taxReference,
  }) =>
      LedgerEntry(
        id: id,
        serial: serial ?? this.serial,
        kind: kind,
        date: date,
        title: title,
        lines: lines,
        method: method,
        accountId: accountId,
        status: status ?? this.status,
        counterparty: counterparty,
        classId: classId,
        toAccountId: toAccountId,
        taxStatus: taxStatus ?? this.taxStatus,
        taxReference: taxReference ?? this.taxReference,
        note: note,
      );
}

final class FinanceAccount {
  const FinanceAccount({
    required this.id,
    required this.name,
    required this.kind,
    required this.openingBalance,
  });

  final String id;
  final String name;
  final AccountKind kind;
  final int openingBalance;
}

/// کالا یا خدمت قابل فروش
final class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.unitPrice,
    required this.vatRate,
    required this.stock,
  });

  final String id;
  final String name;
  final String category;
  final int unitPrice;
  final int vatRate;
  final int stock;
}

final class PayrollRow {
  const PayrollRow({
    required this.id,
    required this.name,
    required this.role,
    required this.fixed,
    required this.commission,
    required this.deduction,
    this.paid = false,
  });

  final String id;
  final String name;
  final String role;
  final int fixed;
  final int commission;
  final int deduction;
  final bool paid;

  int get net => fixed + commission - deduction;

  PayrollRow markPaid() => PayrollRow(
        id: id,
        name: name,
        role: role,
        fixed: fixed,
        commission: commission,
        deduction: deduction,
        paid: true,
      );
}

final class PayrollRun {
  const PayrollRun({
    required this.id,
    required this.period,
    required this.status,
    required this.rows,
  });

  final String id;
  final String period;
  final PayrollStatus status;
  final List<PayrollRow> rows;

  int get totalNet => rows.fold(0, (sum, r) => sum + r.net);

  PayrollRun copyWith({PayrollStatus? status, List<PayrollRow>? rows}) =>
      PayrollRun(
        id: id,
        period: period,
        status: status ?? this.status,
        rows: rows ?? this.rows,
      );
}

/// تنظیمات مالیاتی و اطلاعات فروشنده برای صدور فاکتور الکترونیک
final class TaxSettings {
  const TaxSettings({
    required this.sellerName,
    required this.nationalId,
    required this.economicCode,
    required this.taxMemoryId,
    required this.vatRate,
    required this.eInvoiceEnabled,
  });

  final String sellerName;
  final String nationalId;
  final String economicCode;

  /// شناسه‌ی حافظه‌ی مالیاتی دستگاه فروشنده
  final String taxMemoryId;
  final int vatRate;
  final bool eInvoiceEnabled;

  bool get isComplete =>
      nationalId.isNotEmpty && economicCode.isNotEmpty && taxMemoryId.isNotEmpty;
}

/// تراکنش‌های درگاه و کارت‌خوان برای تطبیق با سندها
final class SettlementItem {
  const SettlementItem({
    required this.id,
    required this.source,
    required this.date,
    required this.amount,
    this.matchedEntryId,
  });

  final String id;
  final String source;
  final DateTime date;
  final int amount;
  final String? matchedEntryId;

  bool get matched => matchedEntryId != null;

  SettlementItem matchWith(String entryId) => SettlementItem(
        id: id,
        source: source,
        date: date,
        amount: amount,
        matchedEntryId: entryId,
      );
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// فیلتر سندها
final class LedgerFilter {
  const LedgerFilter({
    this.period = AccountingPeriod.month,
    this.kind,
    this.method,
    this.accountId,
    this.query = '',
  });

  final AccountingPeriod period;
  final EntryKind? kind;
  final PayMethod? method;
  final String? accountId;
  final String query;

  /// کپی با تغییر فیلدهای داده‌شده. برای پاک کردن یک فیلد اختیاری، مقدار clear* را true بدهید.
  LedgerFilter copy({
    AccountingPeriod? period,
    EntryKind? kind,
    bool clearKind = false,
    PayMethod? method,
    bool clearMethod = false,
    String? accountId,
    bool clearAccount = false,
    String? query,
  }) =>
      LedgerFilter(
        period: period ?? this.period,
        kind: clearKind ? null : (kind ?? this.kind),
        method: clearMethod ? null : (method ?? this.method),
        accountId: clearAccount ? null : (accountId ?? this.accountId),
        query: query ?? this.query,
      );

  bool matchesPeriod(DateTime date, DateTime now) => switch (period) {
        AccountingPeriod.today => _isSameDay(date, now),
        AccountingPeriod.month => date.year == now.year && date.month == now.month,
        AccountingPeriod.fiscalYear => date.year == now.year,
      };

  bool matches(LedgerEntry e, DateTime now) {
    if (!matchesPeriod(e.date, now)) return false;
    if (kind != null && e.kind != kind) return false;
    if (method != null && e.method != method) return false;
    if (accountId != null && e.accountId != accountId) return false;
    final q = query.trim();
    if (q.isNotEmpty) {
      final hay = '${e.serial} ${e.title} ${e.counterparty ?? ''}';
      if (!hay.contains(q)) return false;
    }
    return true;
  }
}

/// خلاصه‌ی مالی یک بازه
final class AccountingSummary {
  const AccountingSummary({
    required this.revenue,
    required this.expenses,
    required this.salaries,
    required this.vatOutput,
    required this.vatInput,
    required this.receivable,
    required this.pendingTax,
    required this.rejectedTax,
  });

  /// درآمد بدون ارزش افزوده (پس از کسر برگشت‌ها)
  final int revenue;
  final int expenses;
  final int salaries;

  /// ارزش افزوده‌ی فروش و شهریه (منهای برگشت)
  final int vatOutput;

  /// ارزش افزوده‌ی هزینه‌ها (قابل تهاتر)
  final int vatInput;
  final int receivable;
  final int pendingTax;
  final int rejectedTax;

  int get netProfit => revenue - expenses - salaries;
  int get vatPayable => vatOutput - vatInput;
}

AccountingSummary summarizeEntries(
  List<LedgerEntry> all, {
  required DateTime now,
  AccountingPeriod period = AccountingPeriod.month,
}) {
  final filter = LedgerFilter(period: period);
  var revenue = 0;
  var expenses = 0;
  var salaries = 0;
  var vatOut = 0;
  var vatIn = 0;
  var receivable = 0;
  var pendingTax = 0;
  var rejectedTax = 0;

  for (final e in all) {
    if (!filter.matchesPeriod(e.date, now)) continue;
    switch (e.kind) {
      case EntryKind.tuition || EntryKind.sale:
        revenue += e.subtotal;
        vatOut += e.vat;
        if (e.status == EntryStatus.pending) receivable += e.total;
      case EntryKind.refund:
        revenue -= e.subtotal;
        vatOut -= e.vat;
      case EntryKind.expense:
        expenses += e.subtotal;
        vatIn += e.vat;
      case EntryKind.salary:
        salaries += e.subtotal;
      case EntryKind.transfer:
        break;
    }
    if (e.taxStatus == TaxStatus.pending) pendingTax++;
    if (e.taxStatus == TaxStatus.rejected) rejectedTax++;
  }

  return AccountingSummary(
    revenue: revenue,
    expenses: expenses,
    salaries: salaries,
    vatOutput: vatOut,
    vatInput: vatIn,
    receivable: receivable,
    pendingTax: pendingTax,
    rejectedTax: rejectedTax,
  );
}

/// موجودی هر حساب = موجودی اولیه + اثر سندهای پرداخت‌شده + انتقال‌ها
Map<String, int> accountBalances(
  List<FinanceAccount> accounts,
  List<LedgerEntry> entries,
) {
  final map = {for (final a in accounts) a.id: a.openingBalance};
  for (final e in entries) {
    if (!e.isCashPaid) continue;
    if (e.kind == EntryKind.transfer) {
      if (map.containsKey(e.accountId)) {
        map[e.accountId] = map[e.accountId]! - e.total;
      }
      final to = e.toAccountId;
      if (to != null && map.containsKey(to)) {
        map[to] = map[to]! + e.total;
      }
      continue;
    }
    if (map.containsKey(e.accountId)) {
      map[e.accountId] = map[e.accountId]! + e.cashEffect;
    }
  }
  return map;
}
