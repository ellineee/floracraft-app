import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  // Login
  static Future<UserModel> login(
    String email,
    String password,
  ) async {
    final response = await ApiService.post('/auth/login', {
      'email': email,
      'password': password,
    });

    if (response is! Map ||
        response['token'] == null ||
        response['user'] is! Map) {
      throw Exception('Respons login dari server tidak sesuai');
    }

    await ApiService.saveToken(response['token'].toString());

    final user = UserModel.fromJson(
      Map<String, dynamic>.from(response['user']),
    );

    await ApiService.saveRole(user.role);

    return user;
  }

  // Register
  static Future<dynamic> register(
    String name,
    String email,
    String password,
  ) async {
    return await ApiService.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  // Logout
  static Future<void> logout() async {
    await ApiService.logout();
  }
}
