class OrderItemModel {
  final int id;
  final int? productId;
  final String? productName;
  final int quantity;
  final double price;

  OrderItemModel({
    required this.id,
    this.productId,
    this.productName,
    required this.quantity,
    required this.price,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: int.parse(json['id'].toString()),
      productId: json['product_id'] == null
          ? null
          : int.parse(json['product_id'].toString()),
      productName: json['product_name'],
      quantity: int.parse(json['quantity'].toString()),
      price: double.parse(json['price'].toString()),
    );
  }
}

class OrderModel {
  final int id;
  final int userId;
  final String orderType;
  final String? customDetail;
  final double totalPrice;
  final String status;
  final String? createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.userId,
    required this.orderType,
    this.customDetail,
    required this.totalPrice,
    required this.status,
    this.createdAt,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      orderType: json['order_type'] ?? 'regular',
      customDetail: json['custom_detail'],
      totalPrice: double.parse(json['total_price'].toString()),
      status: json['status'] ?? 'menunggu',
      createdAt: json['created_at'],
      items: json['items'] == null
          ? []
          : (json['items'] as List)
              .map((item) => OrderItemModel.fromJson(item))
              .toList(),
    );
  }
}
