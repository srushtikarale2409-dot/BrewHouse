import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../config/upi_config.dart';
import '../services/sms_payment_listener.dart';
import '../services/notification_payment_listener.dart';

class UpiQrSheet extends StatefulWidget {
  final double amount;
  final VoidCallback onConfirmedPaid;

  const UpiQrSheet({
    super.key,
    required this.amount,
    required this.onConfirmedPaid,
  });

  static Future<bool?> show(BuildContext context, {required double amount}) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: const Color(0xFF1C1512),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => UpiQrSheet(
        amount: amount,
        onConfirmedPaid: () => Navigator.pop(context, true),
      ),
    );
  }

  @override
  State<UpiQrSheet> createState() => _UpiQrSheetState();
}

class _UpiQrSheetState extends State<UpiQrSheet> {
  final _smsListener = SmsPaymentListener();
  final _notificationListener = NotificationPaymentListener();

  bool _smsAutoDetecting = false;
  bool _notificationAutoDetecting = false;
  bool _paymentConfirmed = false;

  @override
  void initState() {
    super.initState();
    _startSmsListening();
    _startNotificationListening();
  }

  // Both listeners call this same handler — whichever fires first wins,
  // and we guard with _paymentConfirmed so it only fires once even if
  // both detect the same payment moments apart.
  void _handlePaymentDetected() {
    if (_paymentConfirmed || !mounted) return;
    _paymentConfirmed = true;
    widget.onConfirmedPaid();
  }

  Future<void> _startSmsListening() async {
    final granted = await _smsListener.requestPermission();
    if (!mounted) return;
    if (!granted) return; // manual "I've paid" button still works as fallback

    setState(() => _smsAutoDetecting = true);
    _smsListener.listenForPayment(
      expectedAmount: widget.amount,
      onPaymentDetected: _handlePaymentDetected,
    );
  }

  Future<void> _startNotificationListening() async {
    final granted = await _notificationListener.hasPermission();
    if (!mounted) return;
    if (!granted) return; // no in-app prompt exists; see the settings link in build()

    setState(() => _notificationAutoDetecting = true);
    await _notificationListener.listenForPayment(
      expectedAmount: widget.amount,
      onPaymentDetected: _handlePaymentDetected,
    );
  }

  @override
  void dispose() {
    _smsListener.stop();
    _notificationListener.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uri = buildUpiPaymentUri(amount: widget.amount);
    final anyAutoDetecting = _smsAutoDetecting || _notificationAutoDetecting;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF3A2E27),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Scan to pay',
              style: TextStyle(
                color: Color(0xFFF5EBE3),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '₹${widget.amount.toStringAsFixed(2)} · $upiPayeeName',
              style: const TextStyle(color: Color(0xFF8A7466), fontSize: 13),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: uri,
                version: QrVersions.auto,
                size: 220,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              upiId,
              style: const TextStyle(color: Color(0xFF8A7466), fontSize: 12),
            ),
            const SizedBox(height: 20),
            const Text(
              'Open GPay, PhonePe, or any UPI app and scan this code. '
              'Once the payment goes through, tap the button below.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF8A7466), fontSize: 12),
            ),
            if (anyAutoDetecting) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.6,
                      valueColor: AlwaysStoppedAnimation(Color(0xFFE0704A)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "We'll confirm automatically once payment is detected",
                    style: TextStyle(color: Color(0xFFE0704A), fontSize: 11),
                  ),
                ],
              ),
            ] else
              // Shown when notification permission isn't granted yet —
              // gives the user a way to enable it, since Android has no
              // automatic in-app popup for this specific permission.
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TextButton(
                  onPressed: () async {
                    await _notificationListener.openPermissionSettings();
                  },
                  child: const Text(
                    'Enable notification access for faster auto-confirm',
                    style: TextStyle(color: Color(0xFF8A7466), fontSize: 11),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE0704A),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _handlePaymentDetected(),
                child: const Text(
                  "I've paid",
                  style: TextStyle(
                    color: Color(0xFF1C1512),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel',
                  style: TextStyle(color: Color(0xFF8A7466))),
            ),
          ],
        ),
      ),
    );
  }
}