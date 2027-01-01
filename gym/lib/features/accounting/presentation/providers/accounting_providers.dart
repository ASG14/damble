import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/session/session.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../users/domain/models/coach_profile.dart';
import '../../../users/domain/models/person_kind.dart';
import '../../../users/domain/models/staff_profile.dart';
import '../../../users/presentation/providers/users_feed_controller.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../data/mock_accounting_repository.dart';
import '../../domain/accounting_models.dart';
import '../../domain/accounting_repository.dart';

final accountingRepositoryProvider =
    Provider<AccountingRepository>((ref) => MockAccountingRepository());

/// فیلتر فهرست سندها
final ledgerFilterProvider =
    StateProvider<LedgerFilter>((ref) => const LedgerFilter());

/// بازه‌ی گزارش‌ها و خلاصه‌ی داشبورد حسابداری
final reportPeriodProvider =
    StateProvider<AccountingPeriod>((ref) => AccountingPeriod.month);

final accountsProvider = FutureProvider<List<FinanceAccount>>((ref) {
  return ref
      .watch(accountingRepositoryProvider)
      .accounts(gymId: ref.watch(currentGymIdProvider));
});

/// همه‌ی اسناد سال جاری برای محاسبات و خلاصه‌ها
final allEntriesProvider = FutureProvider<List<LedgerEntry>>((ref) {
  return ref.watch(accountingRepositoryProvider).entries(
        gymId: ref.watch(currentGymIdProvider),
        filter: const LedgerFilter(period: AccountingPeriod.fiscalYear),
        now: DateTime.now(),
      );
});

/// سندهای فیلترشده برای فهرست
final ledgerEntriesProvider = FutureProvider<List<LedgerEntry>>((ref) {
  return ref.watch(accountingRepositoryProvider).entries(
        gymId: ref.watch(currentGymIdProvider),
        filter: ref.watch(ledgerFilterProvider),
        now: DateTime.now(),
      );
});

final summaryProvider = Provider<AsyncValue<AccountingSummary>>((ref) {
  final period = ref.watch(reportPeriodProvider);
  final now = DateTime.now();
  return ref
      .watch(allEntriesProvider)
      .whenData((all) => summarizeEntries(all, now: now, period: period));
});

/// موجودی فعلی هر حساب
final balancesProvider = Provider<AsyncValue<Map<String, int>>>((ref) {
  final accounts = ref.watch(accountsProvider);
  final entries = ref.watch(allEntriesProvider);
  if (accounts.hasValue && entries.hasValue) {
    return AsyncValue.data(
        accountBalances(accounts.requireValue, entries.requireValue));
  }
  if (accounts.hasError) return AsyncValue.error(accounts.error!, StackTrace.current);
  return const AsyncLoading();
});

final productsProvider = FutureProvider<List<Product>>((ref) {
  return ref
      .watch(accountingRepositoryProvider)
      .products(gymId: ref.watch(currentGymIdProvider));
});

final payrollRunsProvider = FutureProvider<List<PayrollRun>>((ref) {
  return ref
      .watch(accountingRepositoryProvider)
      .payrollRuns(gymId: ref.watch(currentGymIdProvider));
});

final taxSettingsProvider = FutureProvider<TaxSettings>((ref) {
  return ref
      .watch(accountingRepositoryProvider)
      .taxSettings(gymId: ref.watch(currentGymIdProvider));
});

final settlementsProvider = FutureProvider<List<SettlementItem>>((ref) {
  return ref
      .watch(accountingRepositoryProvider)
      .settlements(gymId: ref.watch(currentGymIdProvider));
});

/// ردیف‌های پیش‌نویس حقوق: حقوق ثابت هر نقش و کمیسیون مربی از شهریه‌ی کلاس‌هایی که تدریس می‌کند.
final payrollSourcesProvider = FutureProvider<List<PayrollRow>>((ref) async {
  final coaches = await ref.watch(coachesProvider.future);
  final classes = await ref.watch(classesProvider.future);
  final entries = await ref.watch(allEntriesProvider.future);
  final staff = ref.watch(usersFeedProvider(PersonKind.staff)).items;
  final now = DateTime.now();
  final monthly = LedgerFilter(period: AccountingPeriod.month);

  final tuition = entries
      .where((e) =>
          e.kind == EntryKind.tuition &&
          e.classId != null &&
          monthly.matchesPeriod(e.date, now))
      .toList();

  final rows = <PayrollRow>[];
  for (final p in coaches) {
    final profile = p.profile;
    if (profile is! CoachProfile) continue;
    final classIds = {
      for (final c in classes)
        if (c.coachIds.contains(p.user.id)) c.id,
    };
    var revenue = 0;
    for (final e in tuition) {
      if (classIds.contains(e.classId)) revenue += e.subtotal;
    }
    rows.add(PayrollRow(
      id: p.user.id.value,
      name: p.user.fullName,
      role: 'مربی',
      fixed: profile.job.fixedIncome,
      commission: revenue * profile.job.commissionPercent ~/ 100,
      deduction: 0,
    ));
  }
  for (final p in staff) {
    final profile = p.profile;
    if (profile is! StaffProfile) continue;
    rows.add(PayrollRow(
      id: p.user.id.value,
      name: p.user.fullName,
      role: profile.jobTitle,
      fixed: profile.job.fixedIncome,
      commission: 0,
      deduction: 0,
    ));
  }
  return rows;
});

/// بعد از هر تغییر، همه‌ی داده‌های حسابداری دوباره خوانده می‌شوند.
void invalidateAccounting(WidgetRef ref) {
  ref.invalidate(accountsProvider);
  ref.invalidate(allEntriesProvider);
  ref.invalidate(ledgerEntriesProvider);
  ref.invalidate(productsProvider);
  ref.invalidate(payrollRunsProvider);
  ref.invalidate(payrollSourcesProvider);
  ref.invalidate(taxSettingsProvider);
  ref.invalidate(settlementsProvider);
}
