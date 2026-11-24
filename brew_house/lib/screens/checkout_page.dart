import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pay/pay.dart';
import 'package:provider/provider.dart';
import '../config/google_pay_config.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/upi_qr_sheet.dart';
import 'order_confirmation_page.dart';
import 'profile_edit_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _placingOrder = false;

  Future<void> _placeOrder(
    BuildContext context, {
    required String paymentMethod,
  }) async {
    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    setState(() => _placingOrder = true);
    try {
      final order = await orderProvider.placeOrder(
        cart.items,
        cart.totalPrice,
        paymentMethod: paymentMethod,
      );
      await cart.clearCart();

      if (!mounted) return;
      setState(() => _placingOrder = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => OrderConfirmationPage(order: order),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _placingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not place order: $e')),
      );
    }
  }

  Future<void> _payWithUpiQr(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final paid = await UpiQrSheet.show(context, amount: cart.totalPrice);
    if (paid == true && mounted) {
      await _placeOrder(context, paymentMethod: 'UPI (Scanned)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final user = context.watch<ProfileProvider>().currentUser;
    final canCheckout = user != null && cart.items.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF1C1512),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1512),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFF5EBE3)),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: Color(0xFFF5EBE3),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Deliver to',
              style: TextStyle(
                color: Color(0xFFF5EBE3),
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF2A211C),
                borderRadius: BorderRadius.circular(14),
              ),
              child: user != null
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: Color(0xFFE0704A), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(
                                  color: Color(0xFFF5EBE3),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                user.address.isEmpty ? 'No address set' : user.address,
                                style: const TextStyle(
                                    color: Color(0xFFB99A85), fontSize: 12),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                user.phone.isEmpty ? 'No phone set' : user.phone,
                                style: const TextStyle(
                                    color: Color(0xFF8A7466), fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProfileEditPage(),
                            ),
                          ),
                          child: const Text('Change',
                              style: TextStyle(color: Color(0xFFE0704A))),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Add your name, phone, and delivery address to continue',
                            style: TextStyle(
                                color: Color(0xFF8A7466), fontSize: 13),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProfileEditPage(),
                            ),
                          ),
                          child: const Text('Add',
                              style: TextStyle(color: Color(0xFFE0704A))),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Order summary',
              style: TextStyle(
                color: Color(0xFFF5EBE3),
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF2A211C),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  for (final item in cart.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.quantity}x ${item.name}',
                                  style: const TextStyle(
                                      color: Color(0xFFF5EBE3)),
                                ),
                                Text(
                                  '${item.size} · ${item.milk}'
                                  '${item.extraShot ? ' · Extra shot' : ''}',
                                  style: const TextStyle(
                                    color: Color(0xFF8A7466),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            item.totalPrice.toStringAsFixed(2),
                            style: const TextStyle(color: Color(0xFF8A7466)),
                          ),
                        ],
                      ),
                    ),
                  const Divider(color: Color(0xFF3A2E27), height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          color: Color(0xFFF5EBE3),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        cart.totalPrice.toStringAsFixed(2),
                        style: const TextStyle(
                          color: Color(0xFFE0704A),
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE0704A),
                    disabledBackgroundColor: const Color(0xFF3A2E27),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: (!canCheckout || _placingOrder)
                      ? null
                      : () => _placeOrder(context, paymentMethod: 'Cash'),
                  child: _placingOrder
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation(Color(0xFF1C1512)),
                          ),
                        )
                      : Text(
                          canCheckout
                              ? 'Place order (Cash) · ${cart.totalPrice.toStringAsFixed(2)}'
                              : 'Complete your profile to order',
                          style: TextStyle(
                            color: canCheckout
                                ? const Color(0xFF1C1512)
                                : const Color(0xFF8A7466),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              if (canCheckout && !_placingOrder) ...[
                if (!kIsWeb) ...[
                  const SizedBox(height: 10),
                  GooglePayButton(
                    paymentConfiguration:
                        PaymentConfiguration.fromJsonString(googlePayConfig),
                    paymentItems: [
                      PaymentItem(
                        label: 'Brew House Order',
                        amount: cart.totalPrice.toStringAsFixed(2),
                        status: PaymentItemStatus.final_price,
                      ),
                    ],
                    type: GooglePayButtonType.pay,
                    width: double.infinity,
                    height: 48,
                    onPaymentResult: (result) {
                      _placeOrder(context, paymentMethod: 'Google Pay');
                    },
                    loadingIndicator:
                        const Center(child: CircularProgressIndicator()),
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF3A2E27)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _payWithUpiQr(context),
                    icon: const Icon(Icons.qr_code_scanner,
                        color: Color(0xFFE0704A), size: 20),
                    label: const Text(
                      'Pay via GPay / UPI Scanner',
                      style: TextStyle(
                        color: Color(0xFFF5EBE3),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}