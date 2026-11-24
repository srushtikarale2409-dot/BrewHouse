import 'package:flutter/material.dart';

class DrinkCard extends StatefulWidget {
  final String name;
  final String price;
  final String imagePath;
  final VoidCallback onAdd;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const DrinkCard({
    super.key,
    required this.name,
    required this.price,
    required this.imagePath,
    required this.onAdd,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  State<DrinkCard> createState() => _DrinkCardState();
}

class _DrinkCardState extends State<DrinkCard> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) => setState(() => _scale = 0.9);
  void _onTapUp(TapUpDetails details) => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF2A211C),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Hero(
                  tag: widget.name,
                  child: Image.asset(
                    widget.imagePath,
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 90,
                      color: const Color(0xFF3A2E27),
                      child:
                          const Icon(Icons.coffee, color: Color(0xFFE0704A)),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: GestureDetector(
                  onTap: widget.onFavoriteToggle,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Color(0xCC1C1512),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 16,
                      color: widget.isFavorite
                          ? const Color(0xFFE0704A)
                          : const Color(0xFFB99A85),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFFF5EBE3),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.price,
                style: const TextStyle(fontSize: 14, color: Color(0xFF8A7466)),
              ),
              GestureDetector(
                onTapDown: _onTapDown,
                onTapUp: _onTapUp,
                onTap: widget.onAdd,
                child: AnimatedScale(
                  scale: _scale,
                  duration: const Duration(milliseconds: 100),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE0704A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, size: 14, color: Color(0xFF1C1512)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}