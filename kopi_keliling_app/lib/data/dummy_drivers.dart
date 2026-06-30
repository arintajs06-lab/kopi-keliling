import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/models/app_user.dart';
import 'package:kopi_keliling_app/models/driver_account.dart';
import 'package:kopi_keliling_app/models/order_record.dart';

/// Driver mobil default cabang Indonesia – Jakarta.
final kDefaultDriverAccounts = [
  DriverAccount(
    id: 'driver_budi',
    email: 'budi@kopikeliling.id',
    password: 'driver123',
    name: 'Budi Santoso',
    platMotor: 'B-1234-XYZ',
    areaRute: 'Sudirman & Thamrin',
    vehicleType: 'mobil',
    branchId: 'ID',
    districtPermit: 'DKI-2024-001',
    stockByMenu: Map<String, int>.from(kDefaultStockByMenu),
  ),
  DriverAccount(
    id: 'driver_siti',
    email: 'siti@kopikeliling.id',
    password: 'driver123',
    name: 'Siti Rahayu',
    platMotor: 'B-5678-UVW',
    areaRute: 'Kuningan & Menteng',
    vehicleType: 'mobil',
    branchId: 'ID',
    districtPermit: 'DKI-2024-002',
    stockByMenu: Map<String, int>.from(kDefaultStockByMenu),
  ),
];

DriverAccount? findDriverByEmail(
  String email, {
  required List<DriverAccount> accounts,
}) {
  final normalized = email.trim().toLowerCase();
  for (final d in accounts) {
    if (d.email == normalized) return d;
  }
  return null;
}

DriverAccount? findDriverById(
  String id, {
  required List<DriverAccount> accounts,
}) {
  for (final d in accounts) {
    if (d.id == id) return d;
  }
  return null;
}

DriverAccount? findDriverForUser({
  required String userId,
  required String email,
  required List<DriverAccount> accounts,
}) {
  return findDriverById(userId, accounts: accounts) ??
      findDriverByEmail(email, accounts: accounts);
}

/// Gabungkan akun default dengan data Firestore (Firestore menang per email).
List<DriverAccount> mergeDriverAccounts(List<DriverAccount> remote) {
  final byEmail = {
    for (final d in kDefaultDriverAccounts) d.email: d,
  };
  for (final d in remote) {
    final existing = byEmail[d.email];
    byEmail[d.email] = existing != null
        ? existing.copyWith(
            id: d.id,
            name: d.name,
            platMotor: d.platMotor,
            areaRute: d.areaRute,
            stockByMenu: d.stockByMenu,
            securityPin: d.securityPin,
            password: d.password,
            vehicleType: d.vehicleType,
            branchId: d.branchId,
            districtPermit: d.districtPermit,
          )
        : d;
  }
  return byEmail.values.toList();
}

List<AppUser> toAppUsers(List<DriverAccount> accounts) =>
    accounts.map((d) => d.asUser).toList();

/// Data pesanan dummy cabang Indonesia dengan menu & harga IDR.
List<OrderRecord> buildDummyOrders() {
  final now = DateTime.now();
  return [
    OrderRecord(
      driverId: 'driver_budi',
      driverName: 'Budi Santoso',
      customerName: 'Pak Joko',
      items: {
        'Espresso': 2,
        'Latte': 1,
        'Kopi Susu': 0,
      },
      extraShot: false,
      condensedMilk: false,
      lessSugar: false,
      paymentMethod: 'QRIS',
      subtotal: 65000,
      addon: 0,
      total: 65000,
      branchId: 'ID',
      currency: 'IDR',
      districtName: 'Jakarta Pusat',
      createdAt: now.subtract(const Duration(hours: 2)),
    ),
    OrderRecord(
      driverId: 'driver_budi',
      driverName: 'Budi Santoso',
      customerName: 'Ibu Ani',
      items: {
        'Espresso': 0,
        'Latte': 2,
        'Kopi Susu': 3,
      },
      extraShot: true,
      condensedMilk: false,
      lessSugar: true,
      paymentMethod: 'Cash',
      subtotal: 95000,
      addon: 5000,
      total: 100000,
      branchId: 'ID',
      currency: 'IDR',
      districtName: 'Jakarta Pusat',
      createdAt: now.subtract(const Duration(hours: 1)),
    ),
    OrderRecord(
      driverId: 'driver_siti',
      driverName: 'Siti Rahayu',
      customerName: 'Budi',
      items: {
        'Espresso': 1,
        'Latte': 1,
        'Kopi Susu': 2,
      },
      extraShot: false,
      condensedMilk: false,
      lessSugar: false,
      paymentMethod: 'ShopeePay',
      subtotal: 75000,
      addon: 0,
      total: 75000,
      branchId: 'ID',
      currency: 'IDR',
      districtName: 'Jakarta Selatan',
      createdAt: now.subtract(const Duration(minutes: 45)),
    ),
  ];
}

Map<String, dynamic> stockItemsForDriver(DriverAccount driver) {
  final items = <String, dynamic>{};
  for (final menu in kCoffeeMenus) {
    final qty = driver.stockByMenu[menu] ?? kDefaultStockPerMenu;
    items[menu] = {
      'name': menu,
      'initial': qty,
      'current': qty,
      'unit': 'gelas',
    };
  }
  return items;
}
