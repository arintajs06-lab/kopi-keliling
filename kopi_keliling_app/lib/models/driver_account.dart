import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/models/app_user.dart';

class DriverAccount {
  const DriverAccount({
    required this.id,
    required this.email,
    required this.password,
    required this.name,
    required this.stockByMenu,
    this.platMotor = '',
    this.areaRute = '',
    this.securityPin = kDefaultDriverPin,
    this.vehicleType = kDefaultVehicleType,
    this.branchId = kBranchId,
    this.districtPermit = '',
  });

  final String id;
  final String email;
  final String password;
  final String name;
  final Map<String, int> stockByMenu;

  /// Nomor plat kendaraan driver (contoh: 'B-1234-XYZ').
  final String platMotor;
  final String areaRute;
  final String securityPin;

  /// Tipe kendaraan (contoh: 'mobil' atau 'motor').
  final String vehicleType;

  /// Kode cabang driver bertugas (contoh: 'ID').
  final String branchId;

  /// Nomor izin berdagang per distrik/wilayah (contoh: 'DKI-2024-001').
  final String districtPermit;

  AppUser get asUser => AppUser(
    id: id,
    email: email,
    name: name,
    role: UserRole.driver,
  );

  factory DriverAccount.fromMap(String id, Map<String, dynamic> data) {
    final stockRaw = data['stockByMenu'] as Map<String, dynamic>? ?? {};
    final stock = <String, int>{};
    for (final menu in kCoffeeMenus) {
      stock[menu] = (stockRaw[menu] as num?)?.toInt() ?? kDefaultStockPerMenu;
    }
    return DriverAccount(
      id: id,
      email: (data['email'] as String? ?? '').toLowerCase(),
      password: data['password'] as String? ?? 'driver123',
      name: data['name'] as String? ?? '',
      // Backward compatible: baca 'platMotor' atau fallback ke 'platMobil' lama
      platMotor: (data['platMotor'] as String?) ??
                 (data['platMobil'] as String?) ?? '',
      areaRute: data['areaRute'] as String? ?? '',
      stockByMenu: stock,
      securityPin: _parsePin(data['securityPin']),
      vehicleType: data['vehicleType'] as String? ?? kDefaultVehicleType,
      branchId: data['branchId'] as String? ?? kBranchId,
      districtPermit: data['districtPermit'] as String? ?? '',
    );
  }

  Map<String, dynamic> toUserMap() => {
    'email': email,
    'name': name,
    'role': 'driver',
    'password': password,
    'platMotor': platMotor,
    'areaRute': areaRute,
    'stockByMenu': stockByMenu,
    'securityPin': securityPin,
    'vehicleType': vehicleType,
    'branchId': branchId,
    'districtPermit': districtPermit,
  };

  DriverAccount copyWith({
    String? id,
    String? email,
    String? password,
    String? name,
    String? platMotor,
    String? areaRute,
    Map<String, int>? stockByMenu,
    String? securityPin,
    String? vehicleType,
    String? branchId,
    String? districtPermit,
  }) {
    return DriverAccount(
      id: id ?? this.id,
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      platMotor: platMotor ?? this.platMotor,
      areaRute: areaRute ?? this.areaRute,
      stockByMenu: stockByMenu ?? this.stockByMenu,
      securityPin: securityPin ?? this.securityPin,
      vehicleType: vehicleType ?? this.vehicleType,
      branchId: branchId ?? this.branchId,
      districtPermit: districtPermit ?? this.districtPermit,
    );
  }

  static String _parsePin(dynamic value) {
    if (value == null) return kDefaultDriverPin;
    final pin = value.toString().trim();
    return pin.length == 6 ? pin : kDefaultDriverPin;
  }

  static DriverAccount createNew({
    required String name,
    required String email,
    required String password,
    String platMotor = '',
    String areaRute = '',
    String securityPin = kDefaultDriverPin,
    String vehicleType = kDefaultVehicleType,
    String branchId = kBranchId,
    String districtPermit = '',
  }) {
    final id = 'driver_${DateTime.now().millisecondsSinceEpoch}';
    return DriverAccount(
      id: id,
      email: email.trim().toLowerCase(),
      password: password,
      name: name.trim(),
      platMotor: platMotor.trim(),
      areaRute: areaRute.trim(),
      stockByMenu: {
        for (final m in kCoffeeMenus) m: kDefaultStockPerMenu,
      },
      securityPin: securityPin,
      vehicleType: vehicleType,
      branchId: branchId,
      districtPermit: districtPermit.trim(),
    );
  }
}
