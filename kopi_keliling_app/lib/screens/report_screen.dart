import 'package:flutter/material.dart';
import 'package:kopi_keliling_app/store/app_store.dart';
import 'package:kopi_keliling_app/utils/formatters.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';
import 'package:kopi_keliling_app/widgets/sales_chart.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final stats = store.getStats();
    final weekly = store.getWeeklyOmzet();
    final target = store.salesTarget;
    final progress = store.targetProgress;
    final bonus = store.bonusEarned;
    final isDriver = store.currentUser?.isDriver == true;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            store.translate('sales_report'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          CardContainer(
            child: Row(
              children: [
                Expanded(
                  child: SmallStatCard(
                    title: store.translate('revenue_today'),
                    value: formatCurrency(stats.omzetHariIni),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SmallStatCard(
                    title: store.translate('total_cups'),
                    value: '${stats.gelasTerjual}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardContainer(
            child: SalesChart(
              weeklyData: weekly,
              totalLabel: formatCurrency(store.weeklyOmzetTotal),
            ),
          ),
          const SizedBox(height: 12),
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.translate('target_bonus_driver'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 12),
                SummaryRow(
                  label: store.translate('daily_target'),
                  value: formatCurrency(target.dailyTarget),
                ),
                SummaryRow(
                  label: store.translate('achievement'),
                  value: formatCurrency(stats.omzetHariIni),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress.clamp(0, 1),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(8),
                  color: progress >= 1
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF4E342E),
                ),
                const SizedBox(height: 4),
                Text(
                  store.translate('of_target', args: {'percent': (progress * 100).toStringAsFixed(0)}),
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                ),
                const Divider(height: 24),
                SummaryRow(
                  label: store.translate('bonus_per_cup'),
                  value: formatCurrency(target.bonusPerGelas),
                ),
                SummaryRow(
                  label: isDriver ? store.translate('your_bonus_today') : store.translate('driver_bonus_today'),
                  value: formatCurrency(bonus),
                  emphasize: true,
                ),
                const SizedBox(height: 4),
                Text(
                  store.translate('total_bonus_formula', args: {
                    'cups': '${stats.gelasTerjual}',
                    'price': formatCurrency(target.bonusPerGelas)
                  }),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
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
                  store.translate('total_summary'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                SummaryRow(
                  label: store.translate('total_revenue_7days'),
                  value: formatCurrency(store.weeklyOmzetTotal),
                ),
                SummaryRow(
                  label: store.translate('total_orders_today'),
                  value: '${stats.jumlahPesanan}',
                ),
                SummaryRow(
                  label: store.translate('total_cups_today'),
                  value: '${stats.gelasTerjual}',
                  emphasize: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
