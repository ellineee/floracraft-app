class ProductModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String? image;
  final int? categoryId;
  final String? categoryName;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    this.image,
    this.categoryId,
    this.categoryName,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: double.parse(json['price'].toString()),
      stock: int.parse(json['stock'].toString()),
      image: json['image'],
      categoryId: json['category_id'] == null
          ? null
          : int.parse(json['category_id'].toString()),
      categoryName: json['category_name'],
    );
  }
}
