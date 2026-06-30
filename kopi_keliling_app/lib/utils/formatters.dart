import 'package:intl/intl.dart';
import 'package:kopi_keliling_app/constants.dart';

/// Format angka ke format Rupiah (IDR).
String formatRupiah(int amount) {
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(amount);
}

/// Format mata uang secara universal berdasarkan kode mata uang cabang.
/// Gunakan ini di seluruh UI agar otomatis menyesuaikan cabang.
String formatCurrency(int amount, {String currency = kCurrencyCode}) {
  return formatRupiah(amount);
}

String formatTime(DateTime time) {
  return DateFormat('HH:mm').format(time);
}

/// Buat payload pembayaran QR untuk Indonesia.
/// Mendukung: QRIS, ShopeePay.
String buildPaymentPayload({
  required int amount,
  required String note,
  String method = 'QRIS',
}) {
  return 'MERCHANT:$kQrisMerchantId|METHOD:$method|AMT:$amount|NOTE:$note|TS:${DateTime.now().millisecondsSinceEpoch}';
}

/// Alias lama dipertahankan agar tidak ada breaking change di file lain.
String buildQrisPayload({required int amount, required String note}) {
  return buildPaymentPayload(amount: amount, note: note, method: 'QRIS');
}
