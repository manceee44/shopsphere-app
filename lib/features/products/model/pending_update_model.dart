import 'package:hive/hive.dart';

part 'pending_update_model.g.dart';

@HiveType(typeId: 1)
class PendingUpdateModel extends HiveObject {
  @HiveField(0)
  final int productId;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final bool synced;

  @HiveField(4)
  final int retryCount;

  @HiveField(5)
  final DateTime createdAt;

  PendingUpdateModel({
    required this.productId,
    required this.title,
    required this.price,
    this.synced = false,
    this.retryCount = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  PendingUpdateModel copyWith({
    int? productId,
    String? title,
    double? price,
    bool? synced,
    int? retryCount,
    DateTime? createdAt,
  }) {
    return PendingUpdateModel(
      productId: productId ?? this.productId,
      title: title ?? this.title,
      price: price ?? this.price,
      synced: synced ?? this.synced,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'title': title,
        'price': price,
        'synced': synced,
        'retryCount': retryCount,
      };
}
