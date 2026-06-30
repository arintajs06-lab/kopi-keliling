import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/data/dummy_drivers.dart';
import 'package:kopi_keliling_app/models/app_user.dart';
import 'package:kopi_keliling_app/models/coffee_stock.dart';
import 'package:kopi_keliling_app/models/driver_account.dart';
import 'package:kopi_keliling_app/models/order_record.dart';
import 'package:kopi_keliling_app/models/route_spot.dart';
import 'package:kopi_keliling_app/services/firebase_service.dart';
import 'package:kopi_keliling_app/utils/firestore_seeder.dart';

class FirestoreRepository {
  FirestoreRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? (FirebaseService.isReady ? FirebaseFirestore.instance : null);

  final FirebaseFirestore? _db;

  bool get isActive => _db != null;

  CollectionReference<Map<String, dynamic>>? get _orders =>
      _db?.collection('orders');
  CollectionReference<Map<String, dynamic>>? get _routes =>
      _db?.collection('routes');

  /// Seed data awal ke Firestore jika koleksi masih kosong.
  /// Dijalankan sekali saat aplikasi pertama kali diinisialisasi.
  Future<void> seedIfEmpty() async {
    if (_db == null) return;

    // Cek apakah sudah pernah di-seed (pakai settings sebagai penanda)
    final settings = await _db.collection('settings').doc('sales_target').get();
    if (settings.exists) {
      final data = settings.data();
      final seededBranch = data?['branchId'];
      if (seededBranch == kBranchId) {
        // Data sudah ada dan sesuai dengan cabang aktif, tidak perlu seed ulang
        return;
      }
    }

    // Belum ada data atau cabang berubah → jalankan full seeder
    await FirestoreSeeder.seedAll();
  }


  Future<List<DriverAccount>> fetchAllDriverAccounts() async {
    if (_db == null) return List.from(kDefaultDriverAccounts);
    final snap = await _db
        .collection('users')
        .where('role', isEqualTo: 'driver')
        .where('branchId', isEqualTo: kBranchId)
        .get();
    if (snap.docs.isEmpty) return List.from(kDefaultDriverAccounts);
    return snap.docs
        .map((d) => DriverAccount.fromMap(d.id, d.data()))
        .toList();
  }

  Future<void> saveDriverAccount(DriverAccount driver) async {
    if (_db == null) return;
    await _db.collection('users').doc(driver.id).set(
      driver.toUserMap(),
      SetOptions(merge: true),
    );
    await _syncDriverStock(driver);
  }

  Future<void> deleteDriverAccount(String driverId) async {
    if (_db == null) return;
    await _db.collection('users').doc(driverId).delete();
    await _db.collection('coffee_stock').doc(driverId).delete();
  }

  Future<void> _ensureDriverStock(DriverAccount driver) async {
    if (_db == null) return;
    final ref = _db.collection('coffee_stock').doc(driver.id);
    final doc = await ref.get();
    if (doc.exists) {
      await _db.collection('users').doc(driver.id).set(
        driver.toUserMap(),
        SetOptions(merge: true),
      );
      return;
    }
    await _syncDriverStock(driver);
  }

  Future<void> _syncDriverStock(DriverAccount driver) async {
    if (_db == null) return;
    await _db.collection('coffee_stock').doc(driver.id).set({
      'driverName': driver.name,
      'platMotor': driver.platMotor,
      'vehicleType': driver.vehicleType,
      'branchId': driver.branchId,
      'areaRute': driver.areaRute,
      'items': stockItemsForDriver(driver),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _db.collection('users').doc(driver.id).set(
      driver.toUserMap(),
      SetOptions(merge: true),
    );
  }

  Future<void> clearAllOrders() async {
    if (_orders == null) return;
    final snap = await _orders!.get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }

  Stream<List<CoffeeStock>> watchDriverStock(String driverId) {
    if (_db == null) return const Stream.empty();
    return _db.collection('coffee_stock').doc(driverId).snapshots().map((doc) {
      if (!doc.exists) return <CoffeeStock>[];
      final items = doc.data()?['items'] as Map<String, dynamic>? ?? {};
      return items.values
          .map((e) => CoffeeStock.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
    });
  }

  Future<List<CoffeeStock>> getDriverStock(String driverId) async {
    if (_db == null) return [];
    final doc = await _db.collection('coffee_stock').doc(driverId).get();
    if (!doc.exists) return [];
    final items = doc.data()?['items'] as Map<String, dynamic>? ?? {};
    return items.values
        .map((e) => CoffeeStock.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> updateDriverStock(
    String driverId,
    String driverName,
    List<CoffeeStock> stocks,
  ) async {
    if (_db == null) return;
    final items = <String, dynamic>{};
    for (final stock in stocks) {
      items[stock.name] = stock.toMap();
    }
    await _db.collection('coffee_stock').doc(driverId).set({
      'driverName': driverName,
      'items': items,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<AppUser>> listDrivers() async {
    final accounts = await fetchAllDriverAccounts();
    return accounts.map((d) => d.asUser).toList();
  }

  Stream<List<OrderRecord>> watchOrders({String? driverId}) {
    if (_orders == null) return const Stream.empty();
    Query<Map<String, dynamic>> query = _orders!
        .where('branchId', isEqualTo: kBranchId);
    if (driverId != null) {
      query = query.where('driverId', isEqualTo: driverId);
    }
    query = query.orderBy('createdAt', descending: true);
    return query.snapshots().map(
      (snap) => snap.docs
          .map((d) => OrderRecord.fromMap(d.id, d.data()))
          .toList(),
    );
  }

  Future<void> addOrder(OrderRecord order) async {
    if (_orders == null) return;
    await _orders!.add(order.toMap());
  }

  Future<void> clearOrdersForDriver(String driverId) async {
    if (_orders == null) return;
    final snap = await _orders!
        .where('driverId', isEqualTo: driverId)
        .get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> resetDriverStock(DriverAccount driver) async {
    await _syncDriverStock(driver);
  }

  Future<void> reduceStockForOrder(String driverId, OrderRecord order) async {
    if (_db == null) return;
    final ref = _db.collection('coffee_stock').doc(driverId);
    final doc = await ref.get();
    if (!doc.exists) return;

    final items = Map<String, dynamic>.from(
      doc.data()?['items'] as Map<String, dynamic>? ?? {},
    );
    order.items.forEach((menu, qty) {
      if (qty <= 0 || !items.containsKey(menu)) return;
      final raw = Map<String, dynamic>.from(items[menu] as Map);
      final current = (raw['current'] as num?)?.toInt() ?? 0;
      raw['current'] = (current - qty).clamp(0, current);
      items[menu] = raw;
    });
    await ref.update({'items': items, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Stream<List<RouteSpot>> watchRoutes() {
    if (_routes == null) return const Stream.empty();
    return _routes!
        .where('branchId', isEqualTo: kBranchId)
        .snapshots()
        .map(
      (snap) => snap.docs
          .map((d) => RouteSpot.fromMap(d.id, d.data()))
          .toList(),
    );
  }

  Future<Map<String, dynamic>?> getSalesTarget() async {
    if (_db == null) return null;
    final doc = await _db.collection('settings').doc('sales_target').get();
    return doc.data();
  }

  /// Mengambil metadata cabang dari koleksi 'branches'.
  Future<Map<String, dynamic>?> getBranchInfo(String branchId) async {
    if (_db == null) return null;
    final doc = await _db.collection('branches').doc(branchId).get();
    return doc.data();
  }
}
