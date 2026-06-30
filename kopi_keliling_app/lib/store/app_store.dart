import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/data/dummy_drivers.dart';
import 'package:kopi_keliling_app/models/app_user.dart';
import 'package:kopi_keliling_app/models/coffee_stock.dart';
import 'package:kopi_keliling_app/models/order_record.dart' show OrderRecord, SalesStats, SalesTarget;
import 'package:kopi_keliling_app/models/driver_account.dart';
import 'package:kopi_keliling_app/models/route_spot.dart';
import 'package:kopi_keliling_app/services/firestore_repository.dart';
import 'package:kopi_keliling_app/utils/localization.dart';

class AppStore extends ChangeNotifier {
  AppStore({FirestoreRepository? repository})
    : _repository = repository ?? FirestoreRepository() {
    _initLocalDefaults();
  }

  String currentLanguage = 'id';

  void setLanguage(String lang) {
    if (currentLanguage == lang) return;
    currentLanguage = lang;
    notifyListeners();
  }

  String translate(String key, {Map<String, String>? args}) {
    final translations = S.data[currentLanguage] ?? S.data['en']!;
    var val = translations[key] ?? S.data['en']![key] ?? key;
    if (args != null) {
      args.forEach((k, v) {
        val = val.replaceAll('{$k}', v);
      });
    }
    return val;
  }

  final FirestoreRepository _repository;
  final List<OrderRecord> transactions = [];
  final List<RouteSpot> routes = [];
  List<CoffeeStock> stocks = [];
  SalesTarget salesTarget = const SalesTarget(dailyTarget: kDefaultDailyTarget, bonusPerGelas: kDefaultBonusPerCup);

  AppUser? currentUser;
  List<AppUser> drivers = [];
  List<DriverAccount> driverAccounts = List.from(kDefaultDriverAccounts);
  StreamSubscription<List<OrderRecord>>? _ordersSub;
  StreamSubscription<List<CoffeeStock>>? _stockSub;
  StreamSubscription<List<RouteSpot>>? _routesSub;

  String? get activeDriverId => currentUser?.isDriver == true ? currentUser!.id : null;

  int get lowStockCount => stocks.where((s) => s.isLow).length;

  Future<void> initialize() async {
    try {
      if (_repository.isActive) {
        await _repository.seedIfEmpty();
        await loadDriverAccounts();
        // Kami komentari agar data tidak terhapus otomatis di Firestore saat aplikasi dijalankan kembali:
        // await resetAllDriverStocksToDefault();
        // await resetAllOrders();
        final targetData = await _repository.getSalesTarget();
        salesTarget = SalesTarget.fromMap(targetData);
        _routesSub = _repository.watchRoutes().listen(
          (data) {
            routes
              ..clear()
              ..addAll(data.isEmpty ? _defaultRoutes : data);
            notifyListeners();
          },
          onError: (_) {
            if (routes.isEmpty) routes.addAll(_defaultRoutes);
            notifyListeners();
          },
        );
      } else {
        if (routes.isEmpty) routes.addAll(_defaultRoutes);
        _syncDriverList();
        await resetAllDriverStocksToDefault();
        await resetAllOrders();
      }
    } catch (_) {
      if (routes.isEmpty) routes.addAll(_defaultRoutes);
      _syncDriverList();
      await resetAllDriverStocksToDefault();
      await resetAllOrders();
    }
    notifyListeners();
  }

  void _syncDriverList() {
    drivers = toAppUsers(driverAccounts);
  }

  DriverAccount? driverById(String id) =>
      findDriverById(id, accounts: driverAccounts);

  DriverAccount? driverForUser(AppUser user) => findDriverForUser(
    userId: user.id,
    email: user.email,
    accounts: driverAccounts,
  );

  Future<void> loadDriverAccounts() async {
    if (_repository.isActive) {
      try {
        final fetched = await _repository.fetchAllDriverAccounts();
        driverAccounts = fetched.isEmpty
            ? List.from(kDefaultDriverAccounts)
            : mergeDriverAccounts(fetched);
      } catch (_) {
        driverAccounts = List.from(kDefaultDriverAccounts);
      }
    }
    _syncDriverList();
    notifyListeners();
  }

  Future<String?> addDriverAccount(DriverAccount driver) async {
    if (driverAccounts.any((d) => d.email == driver.email)) {
      return 'Email sudah digunakan driver lain.';
    }
    driverAccounts.add(driver);
    _syncDriverList();
    if (_repository.isActive) {
      await _repository.saveDriverAccount(driver);
    }
    notifyListeners();
    return null;
  }

  Future<String?> updateDriverAccount(DriverAccount updated) async {
    final index = driverAccounts.indexWhere((d) => d.id == updated.id);
    if (index == -1) return 'Driver tidak ditemukan.';
    final emailTaken = driverAccounts.any(
      (d) => d.id != updated.id && d.email == updated.email,
    );
    if (emailTaken) return 'Email sudah digunakan driver lain.';
    driverAccounts[index] = updated;
    _syncDriverList();
    if (_repository.isActive) {
      await _repository.saveDriverAccount(updated);
    }
    notifyListeners();
    return null;
  }

  Future<String?> deleteDriverAccount(String driverId) async {
    if (driverAccounts.length <= 1) {
      return 'Minimal harus ada 1 driver.';
    }
    driverAccounts.removeWhere((d) => d.id == driverId);
    _syncDriverList();
    if (_repository.isActive) {
      await _repository.deleteDriverAccount(driverId);
    }
    notifyListeners();
    return null;
  }

  Future<void> setUser(AppUser user) async {
    currentUser = user;
    if (user.isDriver) {
      // Kami komentari agar pesanan driver tidak otomatis terhapus saat login kembali:
      // await resetDriverSessionOnLogin();
    }
    try {
      await _bindUserStreams();
    } catch (_) {
      if (user.isDriver) {
        stocks = _defaultStocks();
      }
    }
    notifyListeners();
  }

  /// Kosongkan pesanan & kembalikan stok awal setiap driver login (untuk demo/uji ulang).
  Future<void> resetDriverSessionOnLogin() async {
    final user = currentUser;
    if (user == null || !user.isDriver) return;

    await _ordersSub?.cancel();
    await _stockSub?.cancel();
    _ordersSub = null;
    _stockSub = null;

    transactions.clear();

    final account = driverForUser(user);
    if (account == null) return;

    final index = driverAccounts.indexWhere((d) => d.email == account.email);
    if (index >= 0) {
      driverAccounts[index] = driverAccounts[index].copyWith(
        stockByMenu: Map<String, int>.from(kDefaultStockByMenu),
      );
    }

    final updated = index >= 0 ? driverAccounts[index] : account;
    stocks = _stocksFromDriver(updated);

    if (_repository.isActive) {
      await _repository.clearOrdersForDriver(updated.id);
      await _repository.resetDriverStock(updated);
    }

    notifyListeners();
  }

  Future<void> clearUser() async {
    currentUser = null;
    await _ordersSub?.cancel();
    await _stockSub?.cancel();
    _ordersSub = null;
    _stockSub = null;
    notifyListeners();
  }

  Future<void> _bindUserStreams() async {
    await _ordersSub?.cancel();
    await _stockSub?.cancel();

    final user = currentUser;
    if (user == null) return;

    if (_repository.isActive) {
      if (user.isAdmin) {
        await loadDriverAccounts();
        _ordersSub = _repository.watchOrders().listen(
          _replaceOrders,
          onError: (_) {},
        );
      } else {
        final driverId = driverForUser(user)?.id ?? user.id;
        _ordersSub = _repository.watchOrders(driverId: driverId).listen(
          _replaceOrders,
          onError: (_) {},
        );
        _stockSub = _repository.watchDriverStock(driverId).listen(
          (data) {
            stocks = data.isEmpty ? _defaultStocks() : data;
            notifyListeners();
          },
          onError: (_) {
            stocks = _defaultStocks();
            notifyListeners();
          },
        );
      }
    } else {
      if (user.isDriver) {
        final account = driverForUser(user);
        stocks = account != null
            ? _stocksFromDriver(account)
            : _defaultStocks();
      }
      if (user.isAdmin) {
        _syncDriverList();
      }
    }
  }

  List<CoffeeStock> _stocksFromDriver(DriverAccount driver) {
    return kCoffeeMenus.map((menu) {
      final qty = driver.stockByMenu[menu] ?? kDefaultStockPerMenu;
      return CoffeeStock(
        name: menu,
        initial: qty,
        current: qty,
      );
    }).toList();
  }

  void _replaceOrders(List<OrderRecord> orders) {
    transactions
      ..clear()
      ..addAll(orders);
    notifyListeners();
  }

  DriverAccount? accountById(String driverId) => driverById(driverId);

  Future<void> loadStockForDriver(String driverId) async {
    final account = driverById(driverId);
    if (_repository.isActive) {
      final remote = await _repository.getDriverStock(driverId);
      if (remote.isNotEmpty) {
        stocks = remote;
      } else if (account != null) {
        stocks = _stocksFromDriver(account);
      } else {
        stocks = _defaultStocks();
      }
    } else if (account != null) {
      stocks = _stocksFromDriver(account);
    } else {
      stocks = _defaultStocks();
    }
    notifyListeners();
  }

  Future<void> saveDriverStock(String driverId, String driverName) async {
    _syncStocksToDriverAccount(driverId);
    if (_repository.isActive) {
      await _repository.updateDriverStock(driverId, driverName, stocks);
    }
    notifyListeners();
  }

  void _syncStocksToDriverAccount(String driverId) {
    final index = driverAccounts.indexWhere((d) => d.id == driverId);
    if (index < 0) return;
    driverAccounts[index] = driverAccounts[index].copyWith(
      stockByMenu: {for (final s in stocks) s.name: s.current},
    );
    _syncDriverList();
  }

  /// Kosongkan semua pesanan agar omzet & laporan kembali ke nol.
  Future<void> resetAllOrders() async {
    transactions.clear();
    if (_repository.isActive) {
      await _repository.clearAllOrders();
    }
    notifyListeners();
  }

  /// Kembalikan stok semua driver ke nilai awal (50 gelas per menu).
  Future<void> resetAllDriverStocksToDefault() async {
    for (var i = 0; i < driverAccounts.length; i++) {
      final account = driverAccounts[i].copyWith(
        stockByMenu: Map<String, int>.from(kDefaultStockByMenu),
      );
      driverAccounts[i] = account;
      if (_repository.isActive) {
        await _repository.resetDriverStock(account);
      }
    }
    _syncDriverList();
    final selectedId = currentUser?.isDriver == true
        ? driverForUser(currentUser!)?.id
        : null;
    if (selectedId != null) {
      final account = driverById(selectedId);
      if (account != null) stocks = _stocksFromDriver(account);
    } else {
      stocks = _defaultStocks();
    }
    notifyListeners();
  }

  Future<bool> addOrder(OrderRecord order) async {
    if (currentUser?.isDriver != true) {
      return false;
    }

    if (_repository.isActive) {
      await _repository.addOrder(order);
      if (order.driverId.isNotEmpty) {
        await _repository.reduceStockForOrder(order.driverId, order);
      }
    } else {
      transactions.add(order);
      _reduceLocalStock(order);
    }
    notifyListeners();
    return true;
  }

  void updateStockQuantity(String name, int current) {
    final index = stocks.indexWhere((s) => s.name == name);
    if (index == -1) return;
    stocks[index].current = current.clamp(0, stocks[index].initial);
    notifyListeners();
  }

  void updateStockInitial(String name, int initial) {
    final index = stocks.indexWhere((s) => s.name == name);
    if (index == -1) return;
    stocks[index] = stocks[index].copyWith(
      initial: initial,
      current: stocks[index].current.clamp(0, initial),
    );
    notifyListeners();
  }

  void ensureStockTemplate() {
    for (final menu in kCoffeeMenus) {
      if (!stocks.any((s) => s.name == menu)) {
        stocks.add(
          CoffeeStock(
            name: menu,
            initial: kDefaultStockPerMenu,
            current: kDefaultStockPerMenu,
          ),
        );
      }
    }
    notifyListeners();
  }

  int restockLowItems() {
    var count = 0;
    for (final item in stocks) {
      if (item.isLow) {
        item.current = item.initial;
        count++;
      }
    }
    if (count > 0) notifyListeners();
    return count;
  }

  SalesStats getStats({DateTime? onDate}) {
    final today = onDate ?? DateTime.now();
    var omzet = 0;
    var gelas = 0;
    var orders = 0;
    for (final order in transactions) {
      if (_isSameDay(order.createdAt, today)) {
        omzet += order.total;
        gelas += order.items.values.fold<int>(0, (s, qty) => s + qty);
        orders += 1;
      }
    }
    return SalesStats(
      omzetHariIni: omzet,
      gelasTerjual: gelas,
      jumlahPesanan: orders,
    );
  }

  List<int> getWeeklyOmzet() {
    final now = DateTime.now();
    final result = <int>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(
        Duration(days: i),
      );
      result.add(getStats(onDate: day).omzetHariIni);
    }
    return result;
  }

  int get weeklyOmzetTotal => getWeeklyOmzet().fold<int>(0, (s, v) => s + v);

  int get bonusEarned {
    final stats = getStats();
    return stats.gelasTerjual * salesTarget.bonusPerGelas;
  }

  double get targetProgress {
    if (salesTarget.dailyTarget <= 0) return 0;
    return (getStats().omzetHariIni / salesTarget.dailyTarget).clamp(0.0, 1.5);
  }

  List<(String, int)> get topMenus {
    final counter = <String, int>{};
    for (final trx in transactions) {
      trx.items.forEach((name, qty) {
        counter[name] = (counter[name] ?? 0) + qty;
      });
    }
    final sorted = counter.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).map((e) => (e.key, e.value)).toList();
  }

  void _initLocalDefaults() {
    stocks = _defaultStocks();
    routes.addAll(_defaultRoutes);
  }

  List<CoffeeStock> _defaultStocks() {
    return kCoffeeMenus
        .map(
          (m) => CoffeeStock(
            name: m,
            initial: kDefaultStockPerMenu,
            current: kDefaultStockPerMenu,
          ),
        )
        .toList();
  }

  void _reduceLocalStock(OrderRecord order) {
    order.items.forEach((menu, qty) {
      final index = stocks.indexWhere((s) => s.name == menu);
      if (index == -1) return;
      stocks[index].current = (stocks[index].current - qty).clamp(
        0,
        stocks[index].initial,
      );
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Rute default cabang Indonesia – Jakarta.
  static final List<RouteSpot> _idRoutes = [
    const RouteSpot(
      id: 'r1',
      name: 'Bundaran HI',
      lat: -6.19502,
      lng: 106.82298,
      distance: '1.2 km',
      eta: '8 menit',
      crowd: 'Tinggi',
      districtName: 'Jakarta Pusat',
      branchId: 'ID',
      permitRequired: true,
    ),
    const RouteSpot(
      id: 'r2',
      name: 'Mega Kuningan',
      lat: -6.22789,
      lng: 106.82736,
      distance: '2.5 km',
      eta: '15 menit',
      crowd: 'Tinggi',
      districtName: 'Jakarta Selatan',
      branchId: 'ID',
    ),
    const RouteSpot(
      id: 'r3',
      name: 'Monumen Nasional',
      lat: -6.17539,
      lng: 106.82715,
      distance: '3.0 km',
      eta: '18 menit',
      crowd: 'Sedang',
      districtName: 'Jakarta Pusat',
      branchId: 'ID',
    ),
    const RouteSpot(
      id: 'r4',
      name: 'Kota Tua Jakarta',
      lat: -6.13757,
      lng: 106.81458,
      distance: '5.2 km',
      eta: '25 menit',
      crowd: 'Sedang',
      districtName: 'Jakarta Barat',
      branchId: 'ID',
    ),
  ];

  static List<RouteSpot> get _defaultRoutes => _idRoutes;

  @override
  void dispose() {
    _ordersSub?.cancel();
    _stockSub?.cancel();
    _routesSub?.cancel();
    super.dispose();
  }
}
