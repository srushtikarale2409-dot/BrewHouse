import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';

class CustomizePage extends StatefulWidget {
  final String name;
  final String imagePath;
  final double basePrice;

  const CustomizePage({
    super.key,
    required this.name,
    required this.imagePath,
    required this.basePrice,
  });

  @override
  State<CustomizePage> createState() => _CustomizePageState();
}

class _CustomizePageState extends State<CustomizePage> {
  String selectedSize = 'M';
  String selectedMilk = 'Oat';
  bool extraShot = false;

  final sizePrices = {'S': -20.0, 'M': 0.0, 'L': 30.0};
  final milkOptions = ['Oat', 'Whole', 'Almond'];

  double get totalPrice {
    double price = widget.basePrice + (sizePrices[selectedSize] ?? 0);
    if (extraShot) price += 0.75;
    return price;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1512),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xFFF5EBE3)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'Customize',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF5EBE3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Hero(
                  tag: widget.name,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      widget.imagePath,
                      height: 160,
                      width: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 160,
                        width: 220,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A211C),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.coffee,
                            color: Color(0xFFE0704A), size: 40),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF5EBE3),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Size',
                  style: TextStyle(fontSize: 13, color: Color(0xFF8A7466))),
              const SizedBox(height: 8),
              Row(
                children: sizePrices.keys.map((size) {
                  final isSelected = selectedSize == size;
                  return GestureDetector(
                    onTap: () => setState(() => selectedSize = size),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFE0704A)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFE0704A)
                              : const Color(0xFF3A2E27),
                        ),
                      ),
                      child: Text(
                        size,
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFF1C1512)
                              : const Color(0xFFB99A85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Milk',
                  style: TextStyle(fontSize: 13, color: Color(0xFF8A7466))),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: milkOptions.map((milk) {
                  final isSelected = selectedMilk == milk;
                  return GestureDetector(
                    onTap: () => setState(() => selectedMilk = milk),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFE0704A)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFE0704A)
                              : const Color(0xFF3A2E27),
                        ),
                      ),
                      child: Text(
                        milk,
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFF1C1512)
                              : const Color(0xFFB99A85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Extra shot',
                  style: TextStyle(fontSize: 13, color: Color(0xFF8A7466))),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A211C),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Add espresso shot',
                        style: TextStyle(color: Color(0xFFF5EBE3))),
                    Switch(
                      value: extraShot,
                      activeColor: const Color(0xFFE0704A),
                      onChanged: (value) => setState(() => extraShot = value),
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
                    context.read<CartProvider>().addItem(
                          CartItem(
                            name: widget.name,
                            imagePath: widget.imagePath,
                            size: selectedSize,
                            milk: selectedMilk,
                            extraShot: extraShot,
                            price: totalPrice,
                          ),
                        );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${widget.name} added to cart')),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Add to cart',
                          style: TextStyle(
                              color: Color(0xFF1C1512),
                              fontWeight: FontWeight.w600)),
                      Text(
                        totalPrice.toStringAsFixed(2),
                        style: const TextStyle(
                            color: Color(0xFF1C1512),
                            fontWeight: FontWeight.w600),
                      ),
                    ],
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