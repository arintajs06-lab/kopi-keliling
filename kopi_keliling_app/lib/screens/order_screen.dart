import 'package:flutter/material.dart';
import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/models/order_record.dart';
import 'package:kopi_keliling_app/store/app_store.dart';
import 'package:kopi_keliling_app/utils/formatters.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';
import 'package:kopi_keliling_app/widgets/qris_dialog.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  late final Map<String, int> _qty = {
    for (final m in kCoffeeMenus) m: 0,
  };
  final _customerController = TextEditingController();
  late String payment;
  bool extraShot = false;
  bool condensedMilk = false;
  bool lessSugar = false;

  @override
  void initState() {
    super.initState();
    payment = kPaymentMethods.first;
  }

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  int get _subtotal => _qty.entries.fold<int>(
    0,
    (sum, e) => sum + (kMenuPrices[e.key]! * e.value),
  );

  int get _addon => extraShot ? 5000 : 0;

  int get _total => _subtotal + _addon;

  Future<void> _saveOrder() async {
    final user = widget.store.currentUser;
    if (user == null) return;

    final isCash = payment == 'Cash' || payment == 'Tiền Mặt';
    if (!isCash) {
      final paid = await showQrisPaymentDialog(
        context: context,
        amount: _total,
        customerName: _customerController.text.trim(),
        paymentMethod: payment,
      );
      if (paid != true) return;
    }

    final order = OrderRecord(
      driverId: user.id,
      driverName: user.name,
      customerName: _customerController.text.trim(),
      items: Map.of(_qty),
      extraShot: extraShot,
      condensedMilk: condensedMilk,
      lessSugar: lessSugar,
      paymentMethod: payment,
      subtotal: _subtotal,
      addon: _addon,
      total: _total,
      createdAt: DateTime.now(),
    );

    final ok = await widget.store.addOrder(order);
    if (!mounted) return;

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.store.translate('failed_save_order'))),
      );
      return;
    }

    setState(() {
      _customerController.clear();
      for (final key in _qty.keys) {
        _qty[key] = 0;
      }
      extraShot = false;
      condensedMilk = false;
      lessSugar = false;
      payment = kPaymentMethods.first;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.store.translate('order_saved_success')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canOrder =
        widget.store.currentUser?.isDriver == true ||
        widget.store.currentUser?.isAdmin == true;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Text(
            widget.store.translate('record_order'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            canOrder
                ? widget.store.translate('input_cust_tx')
                : widget.store.translate('driver_login_to_record'),
            style: TextStyle(color: Colors.grey.shade700),
          ),
          if (!canOrder)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: CardContainer(
                child: Text(
                  widget.store.translate('only_driver_record'),
                  style: TextStyle(color: Colors.orange.shade800),
                ),
              ),
            )
          else ...[
            const SizedBox(height: 16),
            CardContainer(
              child: TextField(
                controller: _customerController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: widget.store.translate('customer_name_opt'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            CardContainer(
              child: Column(
                children: kMenuPrices.entries.map((entry) {
                  final menu = entry.key;
                  return _OrderItem(
                    name: menu,
                    price: entry.value,
                    qty: _qty[menu]!,
                    onMinus: () => setState(() {
                      if (_qty[menu]! > 0) _qty[menu] = _qty[menu]! - 1;
                    }),
                    onPlus: () => setState(() => _qty[menu] = _qty[menu]! + 1),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            CardContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.store.translate('addon'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  CheckboxListTile(
                    value: extraShot,
                    contentPadding: EdgeInsets.zero,
                    title: Text('Extra shot (+${formatCurrency(5000)})'),
                    onChanged: (v) => setState(() => extraShot = v ?? false),
                  ),
                  CheckboxListTile(
                    value: condensedMilk,
                    contentPadding: EdgeInsets.zero,
                    title: Text('Susu kental manis (+${formatCurrency(0)})'),
                    onChanged: (v) => setState(() => condensedMilk = v ?? false),
                  ),
                  CheckboxListTile(
                    value: lessSugar,
                    contentPadding: EdgeInsets.zero,
                    title: Text('Less sugar (+${formatCurrency(0)})'),
                    onChanged: (v) => setState(() => lessSugar = v ?? false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            CardContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.store.translate('payment_method'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: payment,
                    decoration: InputDecoration(
                      labelText: widget.store.translate('payment_method'),
                      border: const OutlineInputBorder(),
                    ),
                    items: kPaymentMethods
                        .map((method) => DropdownMenuItem(
                              value: method,
                              child: Text(method),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => payment = val);
                      }
                    },
                  ),
                  if (payment != 'Cash' && payment != 'Tiền Mặt') ...[
                    const SizedBox(height: 12),
                    Text(
                      widget.store.translate('qr_info'),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            CardContainer(
              child: Column(
                children: [
                  SummaryRow(label: widget.store.translate('subtotal'), value: formatCurrency(_subtotal)),
                  SummaryRow(label: widget.store.translate('addon'), value: formatCurrency(_addon)),
                  const Divider(),
                  SummaryRow(
                    label: widget.store.translate('total'),
                    value: formatCurrency(_total),
                    emphasize: true,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _total == 0 ? null : _saveOrder,
                      child: Text(
                        (payment != 'Cash' && payment != 'Tiền Mặt')
                            ? widget.store.translate('save_show_qr')
                            : widget.store.translate('save_order'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderItem extends StatelessWidget {
  const _OrderItem({
    required this.name,
    required this.price,
    required this.qty,
    required this.onMinus,
    required this.onPlus,
  });

  final String name;
  final int price;
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(formatCurrency(price)),
              ],
            ),
          ),
          IconButton(
            onPressed: onMinus,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$qty'),
          IconButton(
            onPressed: onPlus,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
