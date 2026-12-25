import 'package:flutter/material.dart';
import '../services/paypal_config.dart';
import '../services/paypal_service.dart';
import '../theme/app_theme.dart';

Future<void> showBidAcceptPaymentSheet({
  required BuildContext context,
  required double offerPrice,
  required int shipmentId,
  required Future<void> Function() onPaymentSuccess,
}) async {
  final double fee = ((offerPrice * 0.10).clamp(2.50, 15.0) * 100).roundToDouble() / 100;
  final double operationsFee = (offerPrice * 0.01 * 100).roundToDouble() / 100;
  final double subtotal = offerPrice + fee + operationsFee;
  final double paypalFee = ((((subtotal + 0.49) / (1 - 0.0349)) - subtotal) * 100).roundToDouble() / 100;
  final double total = ((subtotal + paypalFee) * 100).roundToDouble() / 100;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalCtx) {
      bool isProcessing = false;
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          Future<void> handlePay() async {
            setModalState(() => isProcessing = true);
            if (PayPalConfig.isLive) {
              await PayPalService.launchPayPalWebCheckout(
                amount: total,
                orderDescription: 'PickUP Bid Acceptance: Shipment #$shipmentId',
              );
            }
            if (modalCtx.mounted) Navigator.pop(modalCtx);
            await onPaymentSuccess();
          }

          return Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pay & Accept Driver Bid',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(modalCtx),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 8),
                _row('Accepted Driver Bid:', '\$${offerPrice.toStringAsFixed(2)}', bold: true),
                _row('PickUP Marketplace Fee:', '\$${fee.toStringAsFixed(2)}'),
                _row('Platform Operations Fee (1%):', '\$${operationsFee.toStringAsFixed(2)}'),
                _row('PayPal Processing Fee (3.49% + \$0.49):', '\$${paypalFee.toStringAsFixed(2)}'),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Marketplace, 1% operations, and PayPal processing fees (\$${(fee + operationsFee + paypalFee).toStringAsFixed(2)}) are non-refundable upon cancellation before pickup.',
                  style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 16),
                if (isProcessing)
                  const Center(child: CircularProgressIndicator(color: AppColors.primary))
                else ...[
                  ElevatedButton(
                    onPressed: handlePay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC439),
                      foregroundColor: const Color(0xFF003087),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: const Text('Pay with PayPal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: handlePay,
                    icon: const Icon(Icons.credit_card, size: 18, color: Colors.white),
                    label: const Text('Debit or Credit Card', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF001C64),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      );
    },
  );
}

Widget _row(String label, String value, {bool bold = false}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.secondaryText)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
      ],
    ),
  );
}
