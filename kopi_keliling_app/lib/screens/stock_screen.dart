import 'package:flutter/material.dart';
import 'package:kopi_keliling_app/store/app_store.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';

/// Stok jenis kopi (bukan bahan baku) — tampilan driver.
class StockScreen extends StatelessWidget {
  const StockScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final stocks = store.stocks;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              store.translate('coffee_stock_title'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              store.translate('stock_ready_desc'),
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            if (store.currentUser?.isDriver != true)
              CardContainer(
                child: Text(
                  store.translate('driver_login_view_stock'),
                  style: TextStyle(color: Colors.orange.shade800),
                ),
              )
            else ...[
              Row(
                children: [
                  Chip(
                    label: Text(store.translate('coffee_types_count', args: {'count': '${stocks.length}'})),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(store.translate('low_stock_count', args: {'count': '${store.lowStockCount}'})),
                    backgroundColor: store.lowStockCount > 0
                        ? const Color(0xFFFFE0B2)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: stocks.isEmpty
                    ? Center(child: Text(store.translate('no_stock_data')))
                    : ListView.separated(
                        itemCount: stocks.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = stocks[index];
                          final progress = item.initial == 0
                              ? 0.0
                              : item.current / item.initial;
                          return StockItemCard(
                            name: item.name,
                            remain:
                                '${item.current} / ${item.initial} ${store.currentLanguage == 'id' ? 'gelas' : 'cups'}',
                            progress: progress,
                            warn: item.isLow,
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
