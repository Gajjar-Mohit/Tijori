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

final settingsStreamProvider = StreamProvider<ShopSetting?>((ref) {
  return ref.watch(shopRepositoryProvider).watchSettings();
});

final productsStreamProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(shopRepositoryProvider).watchProducts();
});

final customersStreamProvider = StreamProvider<List<Customer>>((ref) {
  return ref.watch(shopRepositoryProvider).watchCustomers();
});

final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(shopRepositoryProvider).watchExpenses();
});

final recentBillsStreamProvider = StreamProvider<List<Bill>>((ref) {
  return ref.watch(shopRepositoryProvider).watchRecentBills();
});

final billsWithItemsStreamProvider = StreamProvider<List<BillWithItems>>((ref) {
  return ref.watch(shopRepositoryProvider).watchBillsWithItems();
});

final reversedBillIdsProvider = StreamProvider<Set<int>>((ref) {
  return ref.watch(shopRepositoryProvider).watchReversedBillIds();
});

final dailyHisaabProvider = FutureProvider<DailyHisaab>((ref) {
  // Rebuild whenever bills, expenses, or products change.
  ref.watch(recentBillsStreamProvider);
  ref.watch(expensesStreamProvider);
  ref.watch(productsStreamProvider);
  return ref.watch(shopRepositoryProvider).getDailyHisaab();
});
