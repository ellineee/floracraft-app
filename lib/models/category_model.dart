class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final String? createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      description: json['description'],
      createdAt: json['created_at'],
    );
  }
}
