class CartItem {
  final int? id;
  final String name;
  final String imagePath;
  final String size;
  final String milk;
  final bool extraShot;
  final double price;
  final int quantity;

  CartItem({
    this.id,
    required this.name,
    required this.imagePath,
    required this.size,
    required this.milk,
    required this.extraShot,
    required this.price,
    this.quantity = 1,                  //quantity is optional. If you don't provide it, the default is 1.
  });

  String get variantKey => '$name|$size|$milk|$extraShot';         //Cappuccino|Large|Oat|true
 
  double get totalPrice => price * quantity;

  CartItem copyWith({int? id, int? quantity}) {
    return CartItem(
      id: id ?? this.id,       // The ? in int? means id can be null.
      name: name,
      imagePath: imagePath,
      size: size,
      milk: milk,
      extraShot: extraShot,
      price: price,
      quantity: quantity ?? this.quantity,  //quantity is optional. If you don't provide it, the default is 1.
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(           //This converts a JSON/Map into a CartItem object.
        id: json['id'] as int?,
        name: json['name'] as String,
        imagePath: json['image_path'] as String,
        size: json['size'] as String,
        milk: json['milk'] as String,
        extraShot: json['extra_shot'] as bool,
        price: (json['price'] as num).toDouble(),
        quantity: json['quantity'] as int,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'image_path': imagePath,
        'size': size,
        'milk': milk,
        'extra_shot': extraShot,
        'price': price,
        'quantity': quantity,
      };
}