import '../domain/accounting_models.dart';
import '../domain/accounting_repository.dart';

/// پیاده‌سازی نمایشی حسابداری در حافظه.
class MockAccountingRepository implements AccountingRepository {
  MockAccountingRepository() {
    _seed();
  }

  static const _latency = Duration(milliseconds: 250);

  final _accounts = <FinanceAccount>[];
  final _entries = <LedgerEntry>[];
  final _products = <Product>[];
  final _runs = <PayrollRun>[];
  final _settlements = <SettlementItem>[];
  var _tax = const TaxSettings(
    sellerName: 'باشگاه دمبل',
    nationalId: '1234567890',
    economicCode: '411111111111',
    taxMemoryId: 'TM-0001',
    vatRate: kDefaultVatRate,
    eInvoiceEnabled: true,
  );
  var _seq = 1;
  var _txSeq = 1;

  void _seed() {
    final now = DateTime.now();
    _accounts.addAll(const [
      FinanceAccount(
          id: 'cash', name: 'صندوق اصلی', kind: AccountKind.cash, openingBalance: 5000000),
      FinanceAccount(
          id: 'bank', name: 'بانک ملت', kind: AccountKind.bank, openingBalance: 120000000),
      FinanceAccount(id: 'pos', name: 'کارت‌خوان', kind: AccountKind.pos, openingBalance: 0),
      FinanceAccount(
          id: 'gateway', name: 'درگاه پرداخت', kind: AccountKind.gateway, openingBalance: 0),
    ]);

    _products.addAll(const [
      Product(id: 'p1', name: 'مکمل پروتئین', category: 'مکمل', unitPrice: 850000, vatRate: 9, stock: 12),
      Product(id: 'p2', name: 'شیکر', category: 'لوازم', unitPrice: 120000, vatRate: 9, stock: 30),
      Product(id: 'p3', name: 'حوله ورزشی', category: 'لوازم', unitPrice: 250000, vatRate: 9, stock: 8),
      Product(id: 'p4', name: 'لباس ورزشی', category: 'پوشاک', unitPrice: 900000, vatRate: 9, stock: 5),
    ]);

    // شهریه‌ها
    for (var i = 0; i < 12; i++) {
      final method = PayMethod.values[i % 4];
      final amount = 2400000 + (i % 3) * 600000;
      _entries.add(LedgerEntry(
        id: 'tu$i',
        serial: _serial('INV', _seq++),
        kind: EntryKind.tuition,
        date: now.subtract(Duration(days: i * 2)),
        title: 'شهریه دوره ${i % 3 + 1}',
        counterparty: 'ورزشکار نمونه ${i + 1}',
        classId: 'class-${i % 3 + 1}',
        lines: [
          EntryLine(
              description: 'شهریه ماهانه', quantity: 1, unitPrice: amount, vatRate: kDefaultVatRate),
        ],
        method: method,
        accountId: _accountFor(method),
        status: i % 5 == 0 ? EntryStatus.pending : EntryStatus.paid,
        taxStatus: i % 4 == 0 ? TaxStatus.pending : TaxStatus.accepted,
        taxReference: i % 4 == 0 ? null : 'TX-${1000 + i}',
      ));
    }

    // فروش محصول
    for (var i = 0; i < 6; i++) {
      final p = _products[i % _products.length];
      final method = PayMethod.values[(i + 1) % 4];
      _entries.add(LedgerEntry(
        id: 'sa$i',
        serial: _serial('INV', _seq++),
        kind: EntryKind.sale,
        date: now.subtract(Duration(days: i)),
        title: p.name,
        counterparty: 'خریدار ${i + 1}',
        lines: [
          EntryLine(description: p.name, quantity: i % 2 + 1, unitPrice: p.unitPrice, vatRate: p.vatRate),
        ],
        method: method,
        accountId: _accountFor(method),
        status: EntryStatus.paid,
        taxStatus: i == 2 ? TaxStatus.rejected : TaxStatus.accepted,
        taxReference: i == 2 ? null : 'TX-${2000 + i}',
      ));
    }

    // هزینه‌ها
    _entries.addAll([
      LedgerEntry(
        id: 'ex1',
        serial: _serial('EXP', _seq++),
        kind: EntryKind.expense,
        date: now.subtract(const Duration(days: 3)),
        title: 'اجاره‌ی ماهانه',
        lines: const [EntryLine(description: 'اجاره', quantity: 1, unitPrice: 45000000, vatRate: 0)],
        method: PayMethod.transfer,
        accountId: 'bank',
        status: EntryStatus.paid,
      ),
      LedgerEntry(
        id: 'ex2',
        serial: _serial('EXP', _seq++),
        kind: EntryKind.expense,
        date: now.subtract(const Duration(days: 5)),
        title: 'خرید تجهیزات',
        counterparty: 'فروشگاه تجهیزات',
        lines: const [
          EntryLine(description: 'دستگاه تردمیل', quantity: 1, unitPrice: 30000000, vatRate: kDefaultVatRate),
        ],
        method: PayMethod.transfer,
        accountId: 'bank',
        status: EntryStatus.paid,
      ),
      LedgerEntry(
        id: 'ex3',
        serial: _serial('EXP', _seq++),
        kind: EntryKind.expense,
        date: now.subtract(const Duration(days: 8)),
        title: 'قبض برق و آب',
        lines: const [EntryLine(description: 'قبوض', quantity: 1, unitPrice: 8000000, vatRate: 0)],
        method: PayMethod.cash,
        accountId: 'cash',
        status: EntryStatus.paid,
      ),
    ]);

    // تسویه‌های درگاه و کارت‌خوان
    for (var i = 0; i < 6; i++) {
      final source = i.isEven ? 'درگاه آنلاین' : 'کارت‌خوان';
      final amount = 2400000 + (i % 3) * 600000;
      _settlements.add(SettlementItem(
        id: 'st$i',
        source: source,
        date: now.subtract(Duration(days: i * 2)),
        amount: (amount * 1.09).round(),
        matchedEntryId: i < 3 ? 'tu${i * 2}' : null,
      ));
    }
  }

  String _accountFor(PayMethod m) => switch (m) {
        PayMethod.cash => 'cash',
        PayMethod.pos => 'pos',
        PayMethod.online => 'gateway',
        PayMethod.transfer || PayMethod.wallet => 'bank',
      };

  String _serial(String prefix, int n) =>
      '$prefix-${DateTime.now().year}-${n.toString().padLeft(5, '0')}';

  String _txId() => 'tx${_txSeq++}';

  Future<void> _wait() => Future<void>.delayed(_latency);

  @override
  Future<List<FinanceAccount>> accounts({required String gymId}) async {
    await _wait();
    return List.unmodifiable(_accounts);
  }

  @override
  Future<List<LedgerEntry>> entries({
    required String gymId,
    required LedgerFilter filter,
    required DateTime now,
  }) async {
    await _wait();
    final list = _entries.where((e) => filter.matches(e, now)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<LedgerEntry> addEntry({required String gymId, required LedgerEntry entry}) async {
    await _wait();
    if (entry.total <= 0) {
      throw const AccountingException('مبلغ سند باید بیشتر از صفر باشد.');
    }
    final serialPrefix = entry.kind.isIncome ? 'INV' : 'EXP';
    final saved = LedgerEntry(
      id: _txId(),
      serial: _serial(serialPrefix, _seq++),
      kind: entry.kind,
      date: entry.date,
      title: entry.title,
      lines: entry.lines,
      method: entry.method,
      accountId: entry.accountId,
      status: entry.status,
      counterparty: entry.counterparty,
      classId: entry.classId,
      taxStatus: entry.kind.isIncome ? TaxStatus.pending : null,
      note: entry.note,
    );
    _entries.add(saved);
    return saved;
  }

  int _indexOf(String id) {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i < 0) throw const AccountingException('سند یافت نشد.');
    return i;
  }

  @override
  Future<void> refund({required String gymId, required String entryId}) async {
    await _wait();
    final i = _indexOf(entryId);
    final original = _entries[i];
    if (!original.kind.isIncome || original.status != EntryStatus.paid) {
      throw const AccountingException('فقط اسناد دریافتی پرداخت‌شده قابل برگشت هستند.');
    }
    _entries[i] = original.copyWith(status: EntryStatus.refunded);
    _entries.add(LedgerEntry(
      id: _txId(),
      serial: _serial('CN', _seq++),
      kind: EntryKind.refund,
      date: DateTime.now(),
      title: 'برگشت: ${original.title}',
      counterparty: original.counterparty,
      lines: original.lines,
      method: original.method,
      accountId: original.accountId,
      status: EntryStatus.paid,
      taxStatus: TaxStatus.pending,
      note: 'سند معکوس ${original.serial}',
    ));
  }

  @override
  Future<void> sendToTaxAuthority({required String gymId, required String entryId}) async {
    await _wait();
    if (!_tax.isComplete) {
      throw const AccountingException(
          'ابتدا شناسه‌ی حافظه‌ی مالیاتی را در تنظیمات مالیاتی وارد کنید.');
    }
    final i = _indexOf(entryId);
    _entries[i] = _entries[i].copyWith(
      taxStatus: TaxStatus.accepted,
      taxReference: 'TX-${DateTime.now().millisecondsSinceEpoch % 100000}',
    );
  }

  @override
  Future<void> transfer({
    required String gymId,
    required String fromId,
    required String toId,
    required int amount,
    required String note,
  }) async {
    await _wait();
    if (fromId == toId) {
      throw const AccountingException('حساب مبدأ و مقصد نباید یکی باشند.');
    }
    if (amount <= 0) {
      throw const AccountingException('مبلغ انتقال باید بیشتر از صفر باشد.');
    }
    _entries.add(LedgerEntry(
      id: _txId(),
      serial: _serial('TRN', _seq++),
      kind: EntryKind.transfer,
      date: DateTime.now(),
      title: 'انتقال بین حساب‌ها',
      lines: [EntryLine(description: 'انتقال', quantity: 1, unitPrice: amount, vatRate: 0)],
      method: PayMethod.transfer,
      accountId: fromId,
      toAccountId: toId,
      status: EntryStatus.paid,
      note: note,
    ));
  }

  @override
  Future<List<Product>> products({required String gymId}) async {
    await _wait();
    return List.unmodifiable(_products);
  }

  @override
  Future<void> saveProduct({required String gymId, required Product product}) async {
    await _wait();
    final i = _products.indexWhere((p) => p.id == product.id);
    if (i < 0) {
      _products.add(product);
    } else {
      _products[i] = product;
    }
  }

  @override
  Future<List<PayrollRun>> payrollRuns({required String gymId}) async {
    await _wait();
    return List.unmodifiable(_runs.reversed);
  }

  @override
  Future<PayrollRun> createPayrollRun({
    required String gymId,
    required String period,
    required List<PayrollRow> rows,
  }) async {
    await _wait();
    final run = PayrollRun(
      id: 'run${_runs.length + 1}',
      period: period,
      status: PayrollStatus.draft,
      rows: rows,
    );
    _runs.add(run);
    return run;
  }

  @override
  Future<void> approvePayroll({required String gymId, required String runId}) async {
    await _wait();
    final i = _runs.indexWhere((r) => r.id == runId);
    if (i < 0) throw const AccountingException('دوره‌ی حقوق یافت نشد.');
    if (_runs[i].status != PayrollStatus.draft) {
      throw const AccountingException('فقط دوره‌ی پیش‌نویس قابل تأیید است.');
    }
    _runs[i] = _runs[i].copyWith(status: PayrollStatus.approved);
  }

  @override
  Future<void> payPayroll({required String gymId, required String runId}) async {
    await _wait();
    final i = _runs.indexWhere((r) => r.id == runId);
    if (i < 0) throw const AccountingException('دوره‌ی حقوق یافت نشد.');
    final run = _runs[i];
    if (run.status != PayrollStatus.approved) {
      throw const AccountingException('ابتدا دوره‌ی حقوق را تأیید کنید.');
    }
    final paidRows = <PayrollRow>[];
    for (final row in run.rows) {
      if (!row.paid && row.net > 0) {
        _entries.add(LedgerEntry(
          id: _txId(),
          serial: _serial('SAL', _seq++),
          kind: EntryKind.salary,
          date: DateTime.now(),
          title: 'حقوق ${run.period}',
          counterparty: row.name,
          lines: [EntryLine(description: row.role, quantity: 1, unitPrice: row.net, vatRate: 0)],
          method: PayMethod.transfer,
          accountId: 'bank',
          status: EntryStatus.paid,
        ));
      }
      paidRows.add(row.markPaid());
    }
    _runs[i] = run.copyWith(status: PayrollStatus.paid, rows: paidRows);
  }

  @override
  Future<TaxSettings> taxSettings({required String gymId}) async {
    await _wait();
    return _tax;
  }

  @override
  Future<void> saveTaxSettings({required String gymId, required TaxSettings settings}) async {
    await _wait();
    _tax = settings;
  }

  @override
  Future<List<SettlementItem>> settlements({required String gymId}) async {
    await _wait();
    return List.unmodifiable(_settlements);
  }

  @override
  Future<int> autoMatchSettlements({required String gymId}) async {
    await _wait();
    var count = 0;
    final used = _settlements
        .where((s) => s.matched)
        .map((s) => s.matchedEntryId)
        .toSet();
    for (var i = 0; i < _settlements.length; i++) {
      final s = _settlements[i];
      if (s.matched) continue;
      for (final e in _entries) {
        final viaElectronic = e.method == PayMethod.online || e.method == PayMethod.pos;
        if (viaElectronic &&
            e.kind.isIncome &&
            e.status == EntryStatus.paid &&
            e.total == s.amount &&
            !used.contains(e.id)) {
          _settlements[i] = s.matchWith(e.id);
          used.add(e.id);
          count++;
          break;
        }
      }
    }
    return count;
  }
}
