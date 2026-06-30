const kSystemName = 'RacikRute';

// ─── Identifikasi Cabang ───────────────────────────────────────────────────
const kBranchId = 'ID';
const kBranchName = 'Indonesia – Jakarta';
const kBranchCountry = 'Indonesia';
const kBranchTimezone = 'Asia/Jakarta';

// ─── Mata Uang ──────────────────────────────────────────────────────────────
const kCurrencyCode = 'IDR';
const kCurrencySymbol = 'Rp';

// ─── Menu Kopi ────────────────────────────────────────────────────────────
const kCoffeeMenus = [
  'Espresso',
  'Latte',
  'Kopi Susu',
];

const kMenuPrices = {
  'Espresso': 20000,
  'Latte': 25000,
  'Kopi Susu': 15000,
};

const kDefaultStockPerMenu = 50;

/// Stok awal per jenis kopi (semua driver).
final Map<String, int> kDefaultStockByMenu = {
  for (final menu in kCoffeeMenus) menu: kDefaultStockPerMenu,
};

// ─── Pembayaran ───────────────────────────────────────────────────────────
const kQrisMerchantId = 'COFFEEID001';
const kPaymentMethods = ['Cash', 'QRIS', 'ShopeePay'];

// ─── Kendaraan ────────────────────────────────────────────────────────────
const kDefaultVehicleType = 'motor';

// ─── Target Penjualan ──────────────────────────────────────────────────────
const kDefaultDailyTarget = 500000;
const kDefaultBonusPerCup = 500;

// ─── Keamanan PIN Driver ──────────────────────────────────────────────────
const kDefaultDriverPin = '123456';
const kMaxPinAttempts = 3;
const kPinLockMinutes = 5;
