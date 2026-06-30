import 'package:cloud_firestore/cloud_firestore.dart';

/// Jalankan fungsi ini SEKALI dari tombol di AdminScreen atau main() untuk
/// mengisi seluruh data awal ke Firestore project racik-rute.
///
/// Cara pakai: panggil `FirestoreSeeder.seedAll()` dari kode manapun
/// setelah Firebase.initializeApp() selesai.
class FirestoreSeeder {
  static final _db = FirebaseFirestore.instance;

  static Future<void> seedAll() async {
    print('=== 🌱 Memulai seeding Firestore racik-rute ===');
    await _seedBranches();
    await _seedSettings();
    await _seedRoutes();
    await _seedUsers();
    await _seedCoffeeStock();
    await _seedOrders();
    print('=== ✅ Seeding selesai! Semua data berhasil dimasukkan ===');
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 1. BRANCHES – metadata cabang per negara
  // ────────────────────────────────────────────────────────────────────────────
  static Future<void> _seedBranches() async {
    print('📂 Membuat koleksi: branches...');
    final col = _db.collection('branches');

    await col.doc('ID').set({
      'name': 'Indonesia – Jakarta',
      'country': 'Indonesia',
      'currency': 'IDR',
      'currencySymbol': 'Rp',
      'timezone': 'Asia/Jakarta',
      'adminEmail': 'admin@kopikeliling.id',
      'active': true,
      'paymentMethods': ['Cash', 'QRIS', 'ShopeePay'],
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    print('  ✓ branches/ID berhasil dibuat');
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 2. SETTINGS – target penjualan harian
  // ────────────────────────────────────────────────────────────────────────────
  static Future<void> _seedSettings() async {
    print('📂 Membuat koleksi: settings...');
    await _db.collection('settings').doc('sales_target').set({
      'dailyTarget': 500000,
      'bonusPerGelas': 500,
      'currency': 'IDR',
      'branchId': 'ID',
    }, SetOptions(merge: true));
    print('  ✓ settings/sales_target berhasil dibuat');
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 3. ROUTES – titik rute jualan di Jakarta
  // ────────────────────────────────────────────────────────────────────────────
  static Future<void> _seedRoutes() async {
    print('📂 Membuat koleksi: routes...');
    final col = _db.collection('routes');

    final routes = [
      {
        'id': 'route_bundaran_hi',
        'data': {
          'name': 'Bundaran HI',
          'lat': -6.19502,
          'lng': 106.82298,
          'distance': '1.2 km',
          'eta': '8 menit',
          'crowd': 'Tinggi',
          'districtName': 'Jakarta Pusat',
          'branchId': 'ID',
          'permitRequired': true,
        },
      },
      {
        'id': 'route_kuningan',
        'data': {
          'name': 'Mega Kuningan',
          'lat': -6.22789,
          'lng': 106.82736,
          'distance': '2.5 km',
          'eta': '15 menit',
          'crowd': 'Tinggi',
          'districtName': 'Jakarta Selatan',
          'branchId': 'ID',
          'permitRequired': false,
        },
      },
      {
        'id': 'route_monas',
        'data': {
          'name': 'Monumen Nasional',
          'lat': -6.17539,
          'lng': 106.82715,
          'distance': '3.0 km',
          'eta': '18 menit',
          'crowd': 'Sedang',
          'districtName': 'Jakarta Pusat',
          'branchId': 'ID',
          'permitRequired': false,
        },
      },
      {
        'id': 'route_kotatua',
        'data': {
          'name': 'Kota Tua Jakarta',
          'lat': -6.13757,
          'lng': 106.81458,
          'distance': '5.2 km',
          'eta': '25 menit',
          'crowd': 'Sedang',
          'districtName': 'Jakarta Barat',
          'branchId': 'ID',
          'permitRequired': false,
        },
      },
    ];

    for (final r in routes) {
      await col.doc(r['id'] as String).set(r['data'] as Map<String, dynamic>, SetOptions(merge: true));
      print('  ✓ routes/${r['id']} berhasil dibuat');
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 4. USERS – admin + driver Indonesia
  // ────────────────────────────────────────────────────────────────────────────
  static Future<void> _seedUsers() async {
    print('📂 Membuat koleksi: users...');
    final col = _db.collection('users');

    await col.doc('admin_id').set({
      'email': 'admin@kopikeliling.id',
      'name': 'Admin Kopi Keliling Indonesia',
      'role': 'admin',
      'branchId': 'ID',
    }, SetOptions(merge: true));

    await col.doc('driver_budi').set({
      'email': 'budi@kopikeliling.id',
      'name': 'Budi Santoso',
      'role': 'driver',
      'password': 'driver123',
      'platMotor': 'B-1234-XYZ',
      'areaRute': 'Sudirman & Thamrin',
      'vehicleType': 'mobil',
      'branchId': 'ID',
      'districtPermit': 'DKI-2024-001',
      'securityPin': '123456',
      'stockByMenu': {
        'Espresso': 50,
        'Latte': 50,
        'Kopi Susu': 50,
      },
    }, SetOptions(merge: true));

    await col.doc('driver_siti').set({
      'email': 'siti@kopikeliling.id',
      'name': 'Siti Rahayu',
      'role': 'driver',
      'password': 'driver123',
      'platMotor': 'B-5678-UVW',
      'areaRute': 'Kuningan & Menteng',
      'vehicleType': 'mobil',
      'branchId': 'ID',
      'districtPermit': 'DKI-2024-002',
      'securityPin': '123456',
      'stockByMenu': {
        'Espresso': 50,
        'Latte': 50,
        'Kopi Susu': 50,
      },
    }, SetOptions(merge: true));

    print('  ✓ users berhasil dibuat');
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 5. COFFEE_STOCK – stok kopi per driver
  // ────────────────────────────────────────────────────────────────────────────
  static Future<void> _seedCoffeeStock() async {
    print('📂 Membuat koleksi: coffee_stock...');
    final col = _db.collection('coffee_stock');

    final idMenus = ['Espresso', 'Latte', 'Kopi Susu'];

    Map<String, dynamic> buildIdItems() {
      return {
        for (final menu in idMenus)
          menu: {'name': menu, 'initial': 50, 'current': 50, 'unit': 'gelas'},
      };
    }

    await col.doc('driver_budi').set({
      'driverName': 'Budi Santoso',
      'platMotor': 'B-1234-XYZ',
      'vehicleType': 'mobil',
      'branchId': 'ID',
      'areaRute': 'Sudirman & Thamrin',
      'items': buildIdItems(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await col.doc('driver_siti').set({
      'driverName': 'Siti Rahayu',
      'platMotor': 'B-5678-UVW',
      'vehicleType': 'mobil',
      'branchId': 'ID',
      'areaRute': 'Kuningan & Menteng',
      'items': buildIdItems(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    print('  ✓ coffee_stock berhasil dibuat');
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 6. ORDERS – contoh transaksi penjualan cabang Indonesia
  // ────────────────────────────────────────────────────────────────────────────
  static Future<void> _seedOrders() async {
    print('📂 Membuat koleksi: orders...');
    final col = _db.collection('orders');

    final orders = [
      {
        'driverId': 'driver_budi',
        'driverName': 'Budi Santoso',
        'customerName': 'Pak Joko',
        'items': {'Espresso': 2, 'Latte': 1, 'Kopi Susu': 0},
        'extraShot': false,
        'condensedMilk': false,
        'lessSugar': false,
        'paymentMethod': 'QRIS',
        'subtotal': 65000,
        'addon': 0,
        'total': 65000,
        'branchId': 'ID',
        'currency': 'IDR',
        'districtName': 'Jakarta Pusat',
        'createdAt': '2026-06-11T05:00:00.000Z',
      },
      {
        'driverId': 'driver_budi',
        'driverName': 'Budi Santoso',
        'customerName': 'Ibu Ani',
        'items': {'Espresso': 0, 'Latte': 2, 'Kopi Susu': 3},
        'extraShot': true,
        'condensedMilk': false,
        'lessSugar': true,
        'paymentMethod': 'Cash',
        'subtotal': 95000,
        'addon': 5000,
        'total': 100000,
        'branchId': 'ID',
        'currency': 'IDR',
        'districtName': 'Jakarta Pusat',
        'createdAt': '2026-06-11T06:00:00.000Z',
      },
      {
        'driverId': 'driver_siti',
        'driverName': 'Siti Rahayu',
        'customerName': 'Budi',
        'items': {'Espresso': 1, 'Latte': 1, 'Kopi Susu': 2},
        'extraShot': false,
        'condensedMilk': false,
        'lessSugar': false,
        'paymentMethod': 'ShopeePay',
        'subtotal': 75000,
        'addon': 0,
        'total': 75000,
        'branchId': 'ID',
        'currency': 'IDR',
        'districtName': 'Jakarta Selatan',
        'createdAt': '2026-06-11T06:30:00.000Z',
      },
    ];

    for (var i = 0; i < orders.length; i++) {
      await col.add(orders[i]);
      print('  ✓ order_00${i + 1} berhasil ditambahkan');
    }
  }
}
