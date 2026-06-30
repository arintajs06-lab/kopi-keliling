import 'package:kopi_keliling_app/constants.dart';

class RouteSpot {
  const RouteSpot({
    this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.distance,
    required this.eta,
    required this.crowd,
    this.districtName = '',
    this.branchId = kBranchId,
    this.permitRequired = false,
  });

  final String? id;
  final String name;
  final double lat;
  final double lng;
  final String distance;
  final String eta;

  /// Tingkat keramaian lokasi (contoh: 'Tinggi', 'Sedang', 'Rendah').
  final String crowd;

  /// Nama wilayah/distrik tempat titik rute berada (contoh: 'Jakarta Pusat').
  final String districtName;

  /// Kode cabang pemilik rute ini (contoh: 'ID').
  final String branchId;

  /// Apakah lokasi ini memerlukan izin khusus distrik untuk berdagang.
  final bool permitRequired;

  factory RouteSpot.fromMap(String id, Map<String, dynamic> data) {
    return RouteSpot(
      id: id,
      name: data['name'] as String? ?? '',
      lat: (data['lat'] as num?)?.toDouble() ?? 0,
      lng: (data['lng'] as num?)?.toDouble() ?? 0,
      distance: data['distance'] as String? ?? '',
      eta: data['eta'] as String? ?? '',
      crowd: data['crowd'] as String? ?? '',
      districtName: data['districtName'] as String? ?? '',
      branchId: data['branchId'] as String? ?? kBranchId,
      permitRequired: data['permitRequired'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'lat': lat,
    'lng': lng,
    'distance': distance,
    'eta': eta,
    'crowd': crowd,
    'districtName': districtName,
    'branchId': branchId,
    'permitRequired': permitRequired,
  };
}
