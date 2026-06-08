import 'package:hive/hive.dart';

part 'cart_item_model.g.dart';

@HiveType(typeId: 2)
class CartItemModel extends HiveObject {
  @HiveField(0)
  final int productId;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String image;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final int quantity;

  CartItemModel({
    required this.productId,
    required this.title,
    required this.image,
    required this.price,
    this.quantity = 1,
  });

  CartItemModel copyWith({
    int? productId,
    String? title,
    String? image,
    double? price,
    int? quantity,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      title: title ?? this.title,
      image: image ?? this.image,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }

  double get lineTotal => price * quantity;
}
