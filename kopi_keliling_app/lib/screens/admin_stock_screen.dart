import 'package:flutter/material.dart';

import 'package:kopi_keliling_app/models/coffee_stock.dart';

import 'package:kopi_keliling_app/models/driver_account.dart';

import 'package:kopi_keliling_app/store/app_store.dart';

import 'package:kopi_keliling_app/widgets/common_widgets.dart';



/// Admin mengelola stok kopi per driver.

class AdminStockScreen extends StatefulWidget {

  const AdminStockScreen({super.key, required this.store});



  final AppStore store;



  @override

  State<AdminStockScreen> createState() => _AdminStockScreenState();

}



class _AdminStockScreenState extends State<AdminStockScreen> {

  String? _selectedDriverId;

  bool _isLoading = false;



  @override

  void initState() {

    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) => _pickFirstDriverIfNeeded());

  }



  void _pickFirstDriverIfNeeded() {

    final drivers = widget.store.drivers;

    if (drivers.isEmpty) return;

    final validId = _resolveValidDriverId(_selectedDriverId);

    if (validId != null && validId == _selectedDriverId) return;

    _selectDriver(validId ?? drivers.first.id);

  }



  String? _resolveValidDriverId(String? id) {

    if (id == null) return null;

    final exists = widget.store.drivers.any((d) => d.id == id);

    return exists ? id : null;

  }



  Future<void> _selectDriver(String driverId) async {

    setState(() {

      _selectedDriverId = driverId;

      _isLoading = true;

    });

    await widget.store.loadStockForDriver(driverId);

    if (mounted) setState(() => _isLoading = false);

  }



  DriverAccount? get _selectedAccount {

    if (_selectedDriverId == null) return null;

    return widget.store.accountById(_selectedDriverId!);

  }



  @override

  Widget build(BuildContext context) {

    return SafeArea(

      child: AnimatedBuilder(

        animation: widget.store,

        builder: (context, _) {

          final drivers = widget.store.drivers;

          if (drivers.isNotEmpty && _selectedDriverId == null) {

            WidgetsBinding.instance.addPostFrameCallback(

              (_) => _pickFirstDriverIfNeeded(),

            );

          }



          final validDriverId = _resolveValidDriverId(_selectedDriverId);

          final stocks = widget.store.stocks;

          final account = _selectedAccount;



          return Padding(

            padding: const EdgeInsets.all(16),

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                const Text(

                  'Kelola Stok Driver',

                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),

                ),

                const SizedBox(height: 4),

                Text(

                  'Atur stok jenis kopi untuk setiap driver',

                  style: TextStyle(color: Colors.grey.shade700),

                ),

                const SizedBox(height: 16),

                CardContainer(

                  child: drivers.isEmpty

                      ? Text(

                          'Belum ada driver. Tambahkan di tab Driver terlebih dahulu.',

                          style: TextStyle(color: Colors.orange.shade800),

                        )

                      : DropdownButtonFormField<String>(

                          key: ValueKey('driver-$validDriverId'),

                          initialValue: validDriverId,

                          isExpanded: true,

                          decoration: const InputDecoration(

                            labelText: 'Pilih Driver',

                            border: OutlineInputBorder(),

                          ),

                          items: drivers

                              .map(

                                (d) => DropdownMenuItem(

                                  value: d.id,

                                  child: Text(

                                    '${d.name} (${d.email})',

                                    overflow: TextOverflow.ellipsis,

                                  ),

                                ),

                              )

                              .toList(),

                          onChanged: (id) {

                            if (id != null) _selectDriver(id);

                          },

                        ),

                ),

                if (account != null) ...[

                  const SizedBox(height: 10),

                  CardContainer(

                    child: _DriverInfoCard(account: account),

                  ),

                ],

                const SizedBox(height: 12),

                Expanded(

                  child: _isLoading

                      ? const Center(child: CircularProgressIndicator())

                      : drivers.isEmpty

                      ? const Center(child: Text('Tidak ada driver.'))

                      : stocks.isEmpty

                      ? const Center(

                          child: Text('Memuat stok driver...'),

                        )

                      : ListView.separated(

                          itemCount: stocks.length + 1,

                          separatorBuilder: (context, index) =>

                              const SizedBox(height: 10),

                          itemBuilder: (context, index) {

                            if (index == stocks.length) {

                              return Padding(

                                padding: const EdgeInsets.only(top: 4),

                                child: FilledButton.icon(

                                  onPressed: account == null || _isLoading

                                      ? null

                                      : () => _saveStock(account),

                                  icon: const Icon(Icons.save_outlined),

                                  label: const Text('Simpan Stok Driver'),

                                ),

                              );

                            }

                            final stock = stocks[index];

                            return _AdminStockEditor(

                              stock: stock,

                              onCurrentChanged: (v) => widget.store

                                  .updateStockQuantity(stock.name, v),

                              onInitialChanged: (v) => widget.store

                                  .updateStockInitial(stock.name, v),

                            );

                          },

                        ),

                ),

              ],

            ),

          );

        },

      ),

    );

  }



  Future<void> _saveStock(DriverAccount account) async {

    await widget.store.saveDriverStock(account.id, account.name);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(content: Text('Stok ${account.name} berhasil disimpan')),

    );

  }

}



class _DriverInfoCard extends StatelessWidget {

  const _DriverInfoCard({required this.account});



  final DriverAccount account;



  @override

  Widget build(BuildContext context) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Text(

          account.name,

          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),

        ),

        const SizedBox(height: 4),

        Text('Email: ${account.email}', style: const TextStyle(fontSize: 12)),

        Text(

          'Motor: ${account.platMotor.isEmpty ? '-' : account.platMotor} • '

          'Area: ${account.areaRute.isEmpty ? '-' : account.areaRute}',

          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),

          maxLines: 2,

          overflow: TextOverflow.ellipsis,

        ),

      ],

    );

  }

}



class _AdminStockEditor extends StatelessWidget {

  const _AdminStockEditor({

    required this.stock,

    required this.onCurrentChanged,

    required this.onInitialChanged,

  });



  final CoffeeStock stock;

  final ValueChanged<int> onCurrentChanged;

  final ValueChanged<int> onInitialChanged;



  @override

  Widget build(BuildContext context) {

    return CardContainer(

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Row(

            children: [

              Expanded(

                child: Text(

                  stock.name,

                  style: const TextStyle(

                    fontSize: 16,

                    fontWeight: FontWeight.w600,

                  ),

                  overflow: TextOverflow.ellipsis,

                ),

              ),

              if (stock.isLow)

                Container(

                  padding: const EdgeInsets.symmetric(

                    horizontal: 8,

                    vertical: 4,

                  ),

                  decoration: BoxDecoration(

                    color: const Color(0xFFFFE0B2),

                    borderRadius: BorderRadius.circular(8),

                  ),

                  child: const Text(

                    'Menipis',

                    style: TextStyle(fontSize: 11),

                  ),

                ),

            ],

          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(

            value: stock.initial == 0 ? 0 : stock.current / stock.initial,

            minHeight: 8,

            borderRadius: BorderRadius.circular(6),

            color: stock.isLow ? Colors.red.shade400 : const Color(0xFF2E7D32),

            backgroundColor: Colors.grey.shade200,

          ),

          const SizedBox(height: 12),

          _StockStepper(

            label: 'Stok saat ini (gelas)',

            value: stock.current,

            onDecrement: stock.current <= 0

                ? null

                : () => onCurrentChanged(stock.current - 5),

            onIncrement: stock.current >= stock.initial

                ? null

                : () => onCurrentChanged(stock.current + 5),

          ),

          const SizedBox(height: 8),

          _StockStepper(

            label: 'Kapasitas awal (gelas)',

            value: stock.initial,

            onDecrement: stock.initial <= 1

                ? null

                : () => onInitialChanged(stock.initial - 5),

            onIncrement: () => onInitialChanged(stock.initial + 5),

          ),

        ],

      ),

    );

  }

}



class _StockStepper extends StatelessWidget {

  const _StockStepper({

    required this.label,

    required this.value,

    this.onDecrement,

    this.onIncrement,

  });



  final String label;

  final int value;

  final VoidCallback? onDecrement;

  final VoidCallback? onIncrement;



  @override

  Widget build(BuildContext context) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Text(

          label,

          style: const TextStyle(fontSize: 13),

          maxLines: 2,

          overflow: TextOverflow.ellipsis,

        ),

        const SizedBox(height: 4),

        Row(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            IconButton(

              visualDensity: VisualDensity.compact,

              onPressed: onDecrement,

              icon: const Icon(Icons.remove),

            ),

            SizedBox(

              width: 48,

              child: Text(

                '$value',

                textAlign: TextAlign.center,

                style: const TextStyle(

                  fontSize: 18,

                  fontWeight: FontWeight.w600,

                ),

              ),

            ),

            IconButton(

              visualDensity: VisualDensity.compact,

              onPressed: onIncrement,

              icon: const Icon(Icons.add),

            ),

          ],

        ),

      ],

    );

  }

}

