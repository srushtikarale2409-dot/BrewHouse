import 'package:flutter/material.dart';
import '../models/order.dart';

class OrderConfirmationPage extends StatelessWidget {
  final Order order;

  const OrderConfirmationPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1512),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: Color(0xFFE0704A),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Color(0xFF1C1512), size: 44),
              ),
              const SizedBox(height: 24),
              const Text(
                'Order placed!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF5EBE3),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Order #${order.id.substring(order.id.length - 6)}',
                style: const TextStyle(color: Color(0xFF8A7466), fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Paid via ${order.paymentMethod}',
                style: const TextStyle(color: Color(0xFF8A7466), fontSize: 12),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A211C),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in order.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantity}x ${item.name}',
                                style: const TextStyle(color: Color(0xFFF5EBE3)),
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
                          order.total.toStringAsFixed(2),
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
              const Spacer(),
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
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text(
                    'Back to Home',
                    style: TextStyle(
                      color: Color(0xFF1C1512),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}