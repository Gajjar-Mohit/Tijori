import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../data/repositories/shop_repository.dart';

/// Root database provider (overridable in tests with in-memory executor).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  return ShopRepository(ref.watch(appDatabaseProvider));
});

final initialSettingsProvider = Provider<ShopSetting?>((ref) => null);

final settingsStreamProvider = StreamProvider<ShopSetting?>((ref) {
  return ref.watch(shopRepositoryProvider).watchSettings();
});

final storesStreamProvider = StreamProvider<List<Store>>((ref) {
  return ref.watch(shopRepositoryProvider).watchStores();
});

/// Currently selected store UUID; empty string if settings haven't loaded yet.
final activeStoreIdProvider = Provider<String>((ref) {
  return ref.watch(settingsStreamProvider).value?.activeStoreId ?? '';
});

final activeStoreProvider = Provider<Store?>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  final stores = ref.watch(storesStreamProvider).value ?? const [];
  if (storeId.isEmpty) return stores.isEmpty ? null : stores.first;
  for (final s in stores) {
    if (s.id == storeId) return s;
  }
  return stores.isEmpty ? null : stores.first;
});

final productsStreamProvider = StreamProvider<List<Product>>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId.isEmpty) return const Stream.empty();
  return ref.watch(shopRepositoryProvider).watchProducts(storeId: storeId);
});

final customersStreamProvider = StreamProvider<List<Customer>>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId.isEmpty) return const Stream.empty();
  return ref.watch(shopRepositoryProvider).watchCustomers(storeId: storeId);
});

final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId.isEmpty) return const Stream.empty();
  return ref.watch(shopRepositoryProvider).watchExpenses(storeId: storeId);
});

final recentBillsStreamProvider = StreamProvider<List<Bill>>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId.isEmpty) return const Stream.empty();
  return ref.watch(shopRepositoryProvider).watchRecentBills(storeId: storeId);
});

final billsWithItemsStreamProvider = StreamProvider<List<BillWithItems>>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId.isEmpty) return const Stream.empty();
  return ref
      .watch(shopRepositoryProvider)
      .watchBillsWithItems(storeId: storeId);
});

final reversedBillIdsProvider = StreamProvider<Set<String>>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId.isEmpty) return Stream.value(const <String>{});
  return ref
      .watch(shopRepositoryProvider)
      .watchReversedBillIds(storeId: storeId);
});

final pendingOutboxCountProvider = StreamProvider<int>((ref) {
  return ref.watch(shopRepositoryProvider).watchPendingOutboxCount();
});

final dailyHisaabProvider = FutureProvider<DailyHisaab>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  ref.watch(recentBillsStreamProvider);
  ref.watch(expensesStreamProvider);
  ref.watch(productsStreamProvider);
  if (storeId.isEmpty) {
    return const DailyHisaab(
      totalSalesPaise: 0,
      cashPaise: 0,
      upiPaise: 0,
      udhaarPaise: 0,
      expensesPaise: 0,
      estimatedProfitPaise: 0,
      isProfitEstimate: true,
      billCount: 0,
      lowStockProducts: [],
    );
  }
  return ref.watch(shopRepositoryProvider).getDailyHisaab(storeId: storeId);
});
