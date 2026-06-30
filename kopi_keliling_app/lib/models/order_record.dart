import 'package:kopi_keliling_app/constants.dart';

class OrderRecord {
  OrderRecord({
    this.id,
    required this.driverId,
    required this.driverName,
    required this.customerName,
    required this.items,
    required this.extraShot,
    required this.condensedMilk,
    required this.lessSugar,
    required this.paymentMethod,
    required this.subtotal,
    required this.addon,
    required this.total,
    required this.createdAt,
    this.branchId = kBranchId,
    this.currency = kCurrencyCode,
    this.districtName = '',
  });

  final String? id;
  final String driverId;
  final String driverName;
  final String customerName;
  final Map<String, int> items;
  final bool extraShot;
  /// Susu kental manis.
  final bool condensedMilk;
  final bool lessSugar;
  final String paymentMethod;
  final int subtotal;
  final int addon;
  final int total;
  final DateTime createdAt;

  /// Kode cabang operasional (contoh: 'ID' untuk Indonesia).
  final String branchId;

  /// Kode mata uang transaksi (contoh: 'IDR').
  final String currency;

  /// Nama distrik/wilayah tempat penjualan (contoh: 'Jakarta Pusat').
  final String districtName;

  String get summary {
    final lines = items.entries
        .where((e) => e.value > 0)
        .map((e) => '${e.key} x${e.value}')
        .toList();
    if (lines.isEmpty) return 'Đơn hàng';
    return lines.join(', ');
  }

  factory OrderRecord.fromMap(String id, Map<String, dynamic> data) {
    final itemsRaw = data['items'] as Map<String, dynamic>? ?? {};
    return OrderRecord(
      id: id,
      driverId: data['driverId'] as String? ?? '',
      driverName: data['driverName'] as String? ?? '',
      customerName: data['customerName'] as String? ?? '',
      items: itemsRaw.map((k, v) => MapEntry(k, (v as num).toInt())),
      extraShot: data['extraShot'] as bool? ?? false,
      condensedMilk: data['condensedMilk'] as bool? ?? false,
      lessSugar: data['lessSugar'] as bool? ?? false,
      paymentMethod: data['paymentMethod'] as String? ?? 'Tiền Mặt',
      subtotal: (data['subtotal'] as num?)?.toInt() ?? 0,
      addon: (data['addon'] as num?)?.toInt() ?? 0,
      total: (data['total'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(data['createdAt'] as String? ?? '') ??
          DateTime.now(),
      branchId: data['branchId'] as String? ?? kBranchId,
      currency: data['currency'] as String? ?? kCurrencyCode,
      districtName: data['districtName'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'driverId': driverId,
    'driverName': driverName,
    'customerName': customerName,
    'items': items,
    'extraShot': extraShot,
    'condensedMilk': condensedMilk,
    'lessSugar': lessSugar,
    'paymentMethod': paymentMethod,
    'subtotal': subtotal,
    'addon': addon,
    'total': total,
    'createdAt': createdAt.toIso8601String(),
    'branchId': branchId,
    'currency': currency,
    'districtName': districtName,
  };
}

class SalesStats {
  const SalesStats({
    required this.omzetHariIni,
    required this.gelasTerjual,
    required this.jumlahPesanan,
  });

  final int omzetHariIni;
  final int gelasTerjual;
  final int jumlahPesanan;
}

class SalesTarget {
  const SalesTarget({
    required this.dailyTarget,
    required this.bonusPerGelas,
  });

  final int dailyTarget;
  final int bonusPerGelas;

  factory SalesTarget.fromMap(Map<String, dynamic>? data) {
    if (data == null) {
      return const SalesTarget(
        dailyTarget: kDefaultDailyTarget,
        bonusPerGelas: kDefaultBonusPerCup,
      );
    }
    return SalesTarget(
      dailyTarget: (data['dailyTarget'] as num?)?.toInt() ?? kDefaultDailyTarget,
      bonusPerGelas: (data['bonusPerGelas'] as num?)?.toInt() ?? kDefaultBonusPerCup,
    );
  }
}
