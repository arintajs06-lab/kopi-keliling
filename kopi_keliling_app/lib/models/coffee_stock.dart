class CoffeeStock {
  CoffeeStock({
    required this.name,
    required this.initial,
    required this.current,
    this.unit = 'gelas',
  });

  final String name;
  final int initial;
  int current;
  final String unit;

  bool get isLow => current <= (initial * 0.3).ceil();

  factory CoffeeStock.fromMap(Map<String, dynamic> data) {
    return CoffeeStock(
      name: data['name'] as String? ?? '',
      initial: (data['initial'] as num?)?.toInt() ?? 0,
      current: (data['current'] as num?)?.toInt() ?? 0,
      unit: data['unit'] as String? ?? 'gelas',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'initial': initial,
    'current': current,
    'unit': unit,
  };

  CoffeeStock copyWith({int? current, int? initial}) {
    return CoffeeStock(
      name: name,
      initial: initial ?? this.initial,
      current: current ?? this.current,
      unit: unit,
    );
  }
}
