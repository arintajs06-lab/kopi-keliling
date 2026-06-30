const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const fs = require('fs');
const path = require('path');

// Cabang aktif saat ini ('ID' untuk Indonesia)
const ACTIVE_BRANCH = 'ID';

async function main() {
  let appOptions = {
    projectId: 'racik-rute',
  };

  const serviceAccountPath = path.join(__dirname, 'service-account.json');
  if (fs.existsSync(serviceAccountPath)) {
    console.log('🔑 Menggunakan Service Account dari service-account.json...');
    appOptions.credential = cert(require(serviceAccountPath));
  } else {
    console.log('ℹ️ Mencoba menggunakan Application Default Credentials (ADC)...');
  }

  const app = initializeApp(appOptions);

  const db = getFirestore(app);
  db.settings({ ignoreUndefinedProperties: true });

  console.log(`=== 🌱 Mengisi Firestore racik-rute (Cabang Aktif: ${ACTIVE_BRANCH}) ===\n`);

  // ── 1. BRANCHES ──────────────────────────────────────────────────────────────
  console.log('📂 [1/6] Membuat branches...');

  // Hapus dokumen selain ID jika ada
  const branchSnap = await db.collection('branches').get();
  for (const doc of branchSnap.docs) {
    if (doc.id !== 'ID') {
      await doc.ref.delete();
      console.log(`  🗑  Hapus branches/${doc.id} (tidak dipakai)`);
    }
  }

  await db.collection('branches').doc('ID').set({
    name: 'Indonesia – Jakarta',
    country: 'Indonesia',
    currency: 'IDR',
    currencySymbol: 'Rp',
    timezone: 'Asia/Jakarta',
    adminEmail: 'admin@kopikeliling.id',
    active: true,
    paymentMethods: ['Cash', 'QRIS', 'ShopeePay'],
  }, { merge: true });
  console.log('  ✓ branches/ID');

  // ── 2. SETTINGS ──────────────────────────────────────────────────────────────
  console.log('\n📂 [2/6] Membuat settings...');
  await db.collection('settings').doc('sales_target').set({
    dailyTarget: 500000,
    bonusPerGelas: 500,
    currency: 'IDR',
    branchId: 'ID',
  }, { merge: true });
  console.log('  ✓ settings/sales_target');

  // ── 3. USERS ─────────────────────────────────────────────────────────────────
  console.log('\n📂 [3/6] Membuat users...');

  // Hapus user Vietnam jika ada
  await db.collection('users').doc('admin_vn').delete();
  await db.collection('users').doc('driver_nguyen').delete();
  await db.collection('users').doc('driver_tran').delete();

  await db.collection('users').doc('admin_id').set({
    email: 'admin@kopikeliling.id',
    name: 'Admin Kopi Keliling Indonesia',
    role: 'admin',
    branchId: 'ID',
  }, { merge: true });
  console.log('  ✓ users/admin_id');

  await db.collection('users').doc('driver_budi').set({
    email: 'budi@kopikeliling.id',
    name: 'Budi Santoso',
    role: 'driver',
    password: 'driver123',
    platMotor: 'B-1234-XYZ',
    areaRute: 'Sudirman & Thamrin',
    vehicleType: 'mobil',
    branchId: 'ID',
    districtPermit: 'DKI-2024-001',
    securityPin: '123456',
    stockByMenu: {
      'Espresso': 50,
      'Latte': 50,
      'Kopi Susu': 50,
    },
  }, { merge: true });
  console.log('  ✓ users/driver_budi (Budi Santoso)');

  await db.collection('users').doc('driver_siti').set({
    email: 'siti@kopikeliling.id',
    name: 'Siti Rahayu',
    role: 'driver',
    password: 'driver123',
    platMotor: 'B-5678-UVW',
    areaRute: 'Kuningan & Menteng',
    vehicleType: 'mobil',
    branchId: 'ID',
    districtPermit: 'DKI-2024-002',
    securityPin: '123456',
    stockByMenu: {
      'Espresso': 50,
      'Latte': 50,
      'Kopi Susu': 50,
    },
  }, { merge: true });
  console.log('  ✓ users/driver_siti (Siti Rahayu)');


  // ── 4. ROUTES ────────────────────────────────────────────────────────────────
  console.log('\n📂 [4/6] Membuat routes (Jakarta)...');
  
  // Hapus rute Vietnam jika ada
  await db.collection('routes').doc('route_benhthanh').delete();
  await db.collection('routes').doc('route_quan3').delete();
  await db.collection('routes').doc('route_binhthanh').delete();
  await db.collection('routes').doc('route_govap').delete();

  const routes = {
    // Indonesia Routes
    route_bundaran_hi: {
      name: 'Bundaran HI',
      lat: -6.19502, lng: 106.82298,
      distance: '1.2 km', eta: '8 menit', crowd: 'Tinggi',
      districtName: 'Jakarta Pusat', branchId: 'ID', permitRequired: true,
    },
    route_kuningan: {
      name: 'Mega Kuningan',
      lat: -6.22789, lng: 106.82736,
      distance: '2.5 km', eta: '15 menit', crowd: 'Tinggi',
      districtName: 'Jakarta Selatan', branchId: 'ID', permitRequired: false,
    },
    route_monas: {
      name: 'Monumen Nasional',
      lat: -6.17539, lng: 106.82715,
      distance: '3.0 km', eta: '18 menit', crowd: 'Sedang',
      districtName: 'Jakarta Pusat', branchId: 'ID', permitRequired: false,
    },
    route_kotatua: {
      name: 'Kota Tua Jakarta',
      lat: -6.13757, lng: 106.81458,
      distance: '5.2 km', eta: '25 menit', crowd: 'Sedang',
      districtName: 'Jakarta Barat', branchId: 'ID', permitRequired: false,
    },
  };
  for (const [id, data] of Object.entries(routes)) {
    await db.collection('routes').doc(id).set(data, { merge: true });
    console.log(`  ✓ routes/${id}`);
  }

  // ── 5. COFFEE_STOCK ──────────────────────────────────────────────────────────
  console.log('\n📂 [5/6] Membuat coffee_stock...');
  
  // Hapus stock Vietnam jika ada
  await db.collection('coffee_stock').doc('driver_nguyen').delete();
  await db.collection('coffee_stock').doc('driver_tran').delete();

  const idMenus = ['Espresso', 'Latte', 'Kopi Susu'];

  const buildIdItems = () => Object.fromEntries(
    idMenus.map(m => [m, { name: m, initial: 50, current: 50, unit: 'gelas' }])
  );

  await db.collection('coffee_stock').doc('driver_budi').set({
    driverName: 'Budi Santoso',
    platMotor: 'B-1234-XYZ',
    vehicleType: 'mobil',
    branchId: 'ID',
    areaRute: 'Sudirman & Thamrin',
    items: buildIdItems(),
  }, { merge: true });
  console.log('  ✓ coffee_stock/driver_budi');

  await db.collection('coffee_stock').doc('driver_siti').set({
    driverName: 'Siti Rahayu',
    platMotor: 'B-5678-UVW',
    vehicleType: 'mobil',
    branchId: 'ID',
    areaRute: 'Kuningan & Menteng',
    items: buildIdItems(),
  }, { merge: true });
  console.log('  ✓ coffee_stock/driver_siti');

  // ── 6. ORDERS ────────────────────────────────────────────────────────────────
  console.log('\n📂 [6/6] Membuat orders...');
  
  // Hapus order Vietnam lama jika ada
  await db.collection('orders').doc('order_001').delete();
  await db.collection('orders').doc('order_002').delete();
  await db.collection('orders').doc('order_003').delete();
  await db.collection('orders').doc('order_004').delete();
  await db.collection('orders').doc('order_005').delete();
  await db.collection('orders').doc('order_006').delete();

  const orders = [
    // Indonesia Orders
    {
      id: 'order_id_001',
      driverId: 'driver_budi', driverName: 'Budi Santoso',
      customerName: 'Pak Joko',
      items: { 'Espresso': 2, 'Latte': 1, 'Kopi Susu': 0 },
      extraShot: false, condensedMilk: false, lessSugar: false,
      paymentMethod: 'QRIS', subtotal: 65000, addon: 0, total: 65000,
      branchId: 'ID', currency: 'IDR', districtName: 'Jakarta Pusat',
      createdAt: '2026-06-11T05:00:00.000Z',
    },
    {
      id: 'order_id_002',
      driverId: 'driver_budi', driverName: 'Budi Santoso',
      customerName: 'Ibu Ani',
      items: { 'Espresso': 0, 'Latte': 2, 'Kopi Susu': 3 },
      extraShot: true, condensedMilk: false, lessSugar: true,
      paymentMethod: 'Cash', subtotal: 95000, addon: 5000, total: 100000,
      branchId: 'ID', currency: 'IDR', districtName: 'Jakarta Pusat',
      createdAt: '2026-06-11T06:00:00.000Z',
    },
    {
      id: 'order_id_003',
      driverId: 'driver_siti', driverName: 'Siti Rahayu',
      customerName: 'Budi',
      items: { 'Espresso': 1, 'Latte': 1, 'Kopi Susu': 2 },
      extraShot: false, condensedMilk: false, lessSugar: false,
      paymentMethod: 'ShopeePay', subtotal: 75000, addon: 0, total: 75000,
      branchId: 'ID', currency: 'IDR', districtName: 'Jakarta Selatan',
      createdAt: '2026-06-11T06:30:00.000Z',
    },
  ];

  for (const order of orders) {
    const { id, ...data } = order;
    await db.collection('orders').doc(id).set(data, { merge: true });
    console.log(`  ✓ orders/${id} — ${data.customerName} (${data.paymentMethod})`);
  }

  console.log('\n=== ✅ SELESAI! Semua koleksi berhasil dibuat di Firestore racik-rute ===');
  console.log('\nRingkasan koleksi:');
  console.log('  📁 branches   : 1 dokumen (ID)');
  console.log('  📁 settings   : 1 dokumen (sales_target)');
  console.log(`  📁 users      : 3 dokumen (admin_id, driver_budi, driver_siti)`);
  console.log('  📁 routes     : 4 dokumen (4 titik Jakarta)');
  console.log('  📁 coffee_stock: 2 dokumen (driver_budi, driver_siti)');
  console.log('  📁 orders     : 3 dokumen (3 Indonesia)');
  process.exit(0);
}

main().catch(err => {
  console.error('❌ Error:', err.message);
  process.exit(1);
});
