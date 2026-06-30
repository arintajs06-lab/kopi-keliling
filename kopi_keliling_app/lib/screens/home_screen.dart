import 'package:flutter/material.dart';
import 'package:kopi_keliling_app/constants.dart';
import 'package:kopi_keliling_app/store/app_store.dart';
import 'package:kopi_keliling_app/utils/formatters.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onLogout,
    required this.onNavigateToTab,
  });

  final AppStore store;
  final VoidCallback onLogout;
  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final stats = store.getStats();
    final recent = store.transactions.take(5).toList();
    final userName = store.currentUser?.name ?? 'Pengguna';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  kSystemName,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
              ),

              IconButton(
                tooltip: 'Logout',
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            store.translate('welcome_user', args: {'name': userName}),
            style: TextStyle(color: Colors.grey.shade700),
          ),
          if (store.currentUser?.isDriver == true)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                store.translate('mode_driver_helper'),
                style: TextStyle(color: Colors.green.shade700, fontSize: 12),
              ),
            ),
          if (store.currentUser?.isAdmin == true)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                store.translate('mode_admin_helper'),
                style: TextStyle(color: Colors.brown.shade700, fontSize: 12),
              ),
            ),
          const SizedBox(height: 16),
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(store.translate('revenue_today')),
                const SizedBox(height: 8),
                Text(
                  formatCurrency(stats.omzetHariIni),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(store.translate('cups_sold', args: {'count': '${stats.gelasTerjual}'})),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SmallStatCard(
                  title: store.translate('orders'),
                  value: '${stats.jumlahPesanan}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SmallStatCard(
                  title: store.translate('low_stock'),
                  value: '${store.lowStockCount}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: store.currentUser?.isAdmin == true
                ? [
                    ActionChip(
                      avatar: const Icon(Icons.people, size: 18),
                      label: Text(store.translate('manage_drivers')),
                      onPressed: () => onNavigateToTab(2),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.admin_panel_settings, size: 18),
                      label: Text(store.translate('manage_stock')),
                      onPressed: () => onNavigateToTab(1),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.bar_chart, size: 18),
                      label: Text(store.translate('view_reports')),
                      onPressed: () => onNavigateToTab(3),
                    ),
                  ]
                : [
                    ActionChip(
                      avatar: const Icon(Icons.add_box, size: 18),
                      label: Text(store.translate('record_order')),
                      onPressed: () => onNavigateToTab(1),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.map, size: 18),
                      label: Text(store.translate('view_routes')),
                      onPressed: () => onNavigateToTab(3),
                    ),
                  ],
          ),
          const SizedBox(height: 20),
          Text(
            store.translate('recent_transactions'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          CardContainer(
            child: recent.isEmpty
                ? Text(store.translate('no_transactions'))
                : Column(
                    children: [
                      for (var i = 0; i < recent.length; i++) ...[
                        Row(
                          children: [
                            Expanded(child: Text(recent[i].summary)),
                            Text(
                              formatCurrency(recent[i].total),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatTime(recent[i].createdAt),
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        if (i != recent.length - 1) const Divider(height: 20),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
