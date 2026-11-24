import 'package:another_telephony/telephony.dart';
import 'package:flutter/foundation.dart';

/// Listens for incoming SMS and tries to match one against an expected
/// UPI payment amount + merchant name. Purely a client-side UX convenience —
/// this does NOT verify that a payment actually happened; it only detects
/// text that looks like a bank debit SMS. See CheckoutPage/UpiQrSheet notes.
class SmsPaymentListener {
  final Telephony telephony = Telephony.instance;

  /// Merchant/payee name to look for in the SMS body, lowercased for matching.
  /// Should match upiPayeeName in upi_config.dart.
  static const String _merchantMatch = 'brew house';

  Future<bool> requestPermission() async {
    final granted = await telephony.requestPhoneAndSmsPermissions;
    return granted ?? false;
  }

  /// Starts listening for incoming SMS. Calls [onPaymentDetected] the first
  /// time a message looks like a debit SMS matching [expectedAmount].
  void listenForPayment({
    required double expectedAmount,
    required VoidCallback onPaymentDetected,
  }) {
    telephony.listenIncomingSms(
      onNewMessage: (SmsMessage message) {
        final body = message.body ?? '';
        final bodyLower = body.toLowerCase();

        final amountStr = expectedAmount.toStringAsFixed(2);
        final looksLikeDebit = bodyLower.contains('debited');
        final matchesAmount = body.contains(amountStr);
        final matchesMerchant = bodyLower.contains(_merchantMatch);

        debugPrint(
          'SmsPaymentListener: debited=$looksLikeDebit '
          'amount=$matchesAmount merchant=$matchesMerchant | body="$body"',
        );

        if (looksLikeDebit && matchesAmount && matchesMerchant) {
          debugPrint('SmsPaymentListener: match found, confirming payment');
          onPaymentDetected();
        }
      },
      listenInBackground: false,
    );
  }

  /// Call when the sheet closes to avoid leaking a listener.
  void stop() {
    // another_telephony has no explicit unsubscribe API at time of writing;
    // the listener is torn down when the isolate/widget listening to it
    // is disposed. Kept as a hook in case a future package version adds one.
  }
}