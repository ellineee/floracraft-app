import 'dart:typed_data';

import '../models/user_model.dart';
import 'api_service.dart';

class UserService {
  // Mengambil profil pengguna
  static Future<UserModel> getProfile() async {
    final response = await ApiService.get('/users/profile');

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Data profil tidak ditemukan');
    }

    return UserModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  // Mengubah nama dan email
  static Future<dynamic> updateProfile({
    required String name,
    required String email,
  }) async {
    return await ApiService.put('/users/profile', {
      'name': name,
      'email': email,
    });
  }

  // Mengubah foto profil
  static Future<dynamic> updateProfilePhoto({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    return await ApiService.uploadImage(
      '/users/profile-photo',
      imageBytes,
      fileName,
      method: 'PUT',
    );
  }

  // Mengubah password
  static Future<dynamic> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    return await ApiService.put('/users/change-password', {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
  }
}
