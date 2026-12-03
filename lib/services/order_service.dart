import '../models/order_model.dart';
import 'api_service.dart';

class OrderService {
  // Membuat pesanan
  static Future<dynamic> createOrder({
    required String orderType,
    required double totalPrice,
    required List<Map<String, dynamic>> items,
    String? customDetail,
  }) async {
    return await ApiService.post('/orders', {
      'order_type': orderType,
      'total_price': totalPrice,
      'custom_detail': customDetail,
      'items': items,
    });
  }

  // Mengambil pesanan milik pelanggan
  static Future<List<OrderModel>> getMyOrders() async {
    final response = await ApiService.get('/orders/my-orders');

    if (response is! Map || response['data'] is! List) {
      throw Exception('Gagal mengambil riwayat pesanan');
    }

    return (response['data'] as List)
        .map((item) => OrderModel.fromJson(item))
        .toList();
  }

  // Mengambil detail pesanan pelanggan
  static Future<OrderModel> getMyOrderDetail(int id) async {
    final response = await ApiService.get('/orders/my-orders/$id');

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Detail pesanan tidak ditemukan');
    }

    return OrderModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  // Membatalkan pesanan
  static Future<dynamic> cancelOrder(int id) async {
    return await ApiService.put(
      '/orders/my-orders/$id/cancel',
      {},
    );
  }

  // Mengambil semua pesanan untuk admin
  static Future<List<OrderModel>> getAllOrders() async {
    final response = await ApiService.get('/orders/admin/all');

    if (response is! Map || response['data'] is! List) {
      throw Exception('Gagal mengambil semua pesanan');
    }

    return (response['data'] as List)
        .map((item) => OrderModel.fromJson(item))
        .toList();
  }

  // Mengubah status pesanan
  static Future<dynamic> updateOrderStatus({
    required int id,
    required String status,
  }) async {
    return await ApiService.put('/orders/admin/$id/status', {
      'status': status,
    });
  }
}
