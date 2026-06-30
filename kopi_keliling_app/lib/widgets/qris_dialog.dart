import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:kopi_keliling_app/utils/formatters.dart';
import 'package:kopi_keliling_app/widgets/common_widgets.dart';

Future<bool?> showQrisPaymentDialog({
  required BuildContext context,
  required int amount,
  required String customerName,
  String paymentMethod = 'QRIS',
}) {
  final payload = buildPaymentPayload(
    amount: amount,
    note: customerName.isEmpty ? 'Pesanan Kopi' : customerName,
    method: paymentMethod,
  );

  Color brandColor;
  String titleText;

  switch (paymentMethod) {
    case 'ShopeePay':
      brandColor = const Color(0xFFEE4D2D); // Shopee Orange
      titleText = 'Bayar dengan ShopeePay';
      break;
    case 'QRIS':
      brandColor = const Color(0xFF2E7D32); // QRIS Green
      titleText = 'Bayar dengan QRIS';
      break;
    default:
      brandColor = const Color(0xFF4E342E); // Default Brown
      titleText = 'Bayar dengan $paymentMethod';
  }

  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              titleText,
              style: TextStyle(
                color: brandColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Silakan scan kode QR berikut untuk melakukan pembayaran:',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              formatCurrency(amount),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: brandColor,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: CardContainer(
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: QrImageView(
                    data: payload,
                    version: QrVersions.auto,
                    size: 200,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Merchant: RacikRute ($paymentMethod)',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
                  child: const Text('Batal'),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: brandColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Pembayaran Selesai'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
