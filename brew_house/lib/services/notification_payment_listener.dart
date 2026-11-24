import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_notification_listener/flutter_notification_listener.dart';

/// Package names of common UPI apps whose payment notifications we care
/// about. Add more if you want to support other apps' notifications too.
const _knownUpiPackages = {
  'com.google.android.apps.nbu.paisa.user', // Google Pay
  'com.phonepe.app',                        // PhonePe
  'net.one97.paytm',                        // Paytm
};

/// Runs in a background isolate — Android calls this whenever ANY
/// notification is posted on the device. Must stay a top-level or static
/// function with this exact @pragma annotation, per the package's API.
/// functions use when android detects a notification
@pragma('vm:entry-point')
void _notificationCallback(NotificationEvent event) {
  final send = IsolateNameServer.lookupPortByName(
    NotificationPaymentListener.isolatePortName,
  );
  send?.send(event);
}

/// Listens for payment-app notifications (GPay/PhonePe/Paytm "paid"
/// notifications) and tries to match one against an expected amount +
/// merchant name. Same "detects, does not verify" caveat as SMS listening —
/// see SmsPaymentListener for the full explanation.
class NotificationPaymentListener {
  static const String isolatePortName = 'brew_house_notification_port';

  ReceivePort? _receivePort;

  Future<bool> hasPermission() async {
    return await NotificationsListener.hasPermission ?? false;
  }

  /// Opens the system "Notification access" settings screen. There is no
  /// in-app permission dialog for this — Android requires the user to
  /// manually enable it here, per app, once.
  Future<void> openPermissionSettings() async {
    await NotificationsListener.openPermissionSettings();
  }

  /// Starts listening. Call [hasPermission] first — if false, call
  /// [openPermissionSettings] and guide the user instead of calling this.
  Future<void> listenForPayment({
    required double expectedAmount,
    required VoidCallback onPaymentDetected,
  }) async {
    _receivePort = ReceivePort();
    IsolateNameServer.removePortNameMapping(isolatePortName);
    IsolateNameServer.registerPortWithName(_receivePort!.sendPort, isolatePortName);

    _receivePort!.listen((event) {
      if (event is! NotificationEvent) return;

      final packageName = event.packageName ?? '';
      final text = (event.text ?? '').toLowerCase();
      final title = (event.title ?? '').toLowerCase();
      final combined = '$title $text';

      final isKnownUpiApp = _knownUpiPackages.contains(packageName);
      final looksLikePaid = combined.contains('paid') || combined.contains('payment successful');
      final amountStr = expectedAmount.toStringAsFixed(0); // most apps show "₹450" not "₹450.00"
      final matchesAmount = combined.contains(amountStr);
      final matchesMerchant = combined.contains('brew house');

      debugPrint(
        'NotificationPaymentListener: pkg=$packageName knownApp=$isKnownUpiApp '
        'paid=$looksLikePaid amount=$matchesAmount merchant=$matchesMerchant | text="$combined"',
      );

      if (isKnownUpiApp && looksLikePaid && matchesAmount && matchesMerchant) {
        debugPrint('NotificationPaymentListener: match found, confirming payment');
        onPaymentDetected();
      }
    });

    await NotificationsListener.initialize(callbackHandle: _notificationCallback);
  }

  void stop() {
    IsolateNameServer.removePortNameMapping(isolatePortName);
    _receivePort?.close();
    _receivePort = null;
  }
}