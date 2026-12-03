import '../models/category_model.dart';
import 'api_service.dart';

class CategoryService {
  // Mengambil semua kategori
  static Future<List<CategoryModel>> getCategories() async {
    final response = await ApiService.get('/categories');

    if (response is! Map || response['data'] is! List) {
      throw Exception('Gagal mengambil data kategori');
    }

    return (response['data'] as List)
        .map((item) => CategoryModel.fromJson(item))
        .toList();
  }

  // Menambah kategori
  static Future<dynamic> addCategory({
    required String name,
    String? description,
  }) async {
    return await ApiService.post('/categories', {
      'name': name,
      'description': description,
    });
  }

  // Mengubah kategori
  static Future<dynamic> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    return await ApiService.put('/categories/$id', {
      'name': name,
      'description': description,
    });
  }

  // Menghapus kategori
  static Future<dynamic> deleteCategory(int id) async {
    return await ApiService.delete('/categories/$id');
  }
}
