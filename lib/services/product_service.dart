
import 'dart:typed_data';

import '../models/product_model.dart';
import 'api_service.dart';

class ProductService {
  // Mengambil semua produk
  static Future<List<ProductModel>> getProducts() async {
    final response = await ApiService.get('/products');

    List<dynamic> data = [];

    if (response is List) {
      data = response;
    } else if (response is Map) {
      if (response['data'] is List) {
        data = response['data'];
      } else if (response['products'] is List) {
        data = response['products'];
      }
    }

    return data
        .map(
          (item) => ProductModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  // Mengambil detail produk
  static Future<ProductModel> getProductById(int id) async {
    final response = await ApiService.get('/products/$id');

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Produk tidak ditemukan');
    }

    return ProductModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  // Menambah produk beserta gambar
  static Future<dynamic> addProduct({
    required String name,
    required String description,
    required double price,
    required int stock,
    required int categoryId,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    return await ApiService.uploadImage(
      '/products',
      imageBytes,
      fileName,
      fields: {
        'name': name,
        'description': description,
        'price': price.toString(),
        'stock': stock.toString(),
        'category_id': categoryId.toString(),
      },
    );
  }

  // Mengubah produk tanpa mengganti gambar
  static Future<dynamic> updateProduct({
    required int id,
    required String name,
    required String description,
    required double price,
    required int stock,
    required int categoryId,
  }) async {
    return await ApiService.put('/products/$id', {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category_id': categoryId,
    });
  }

  // Menghapus produk
  static Future<dynamic> deleteProduct(int id) async {
    return await ApiService.delete('/products/$id');
  }
}
