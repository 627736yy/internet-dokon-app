
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.37.50.3:8080';
  static const String _tokenKey = 'token';

  // JWT tokenni olish
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // JWT tokenni saqlash
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Tokenni o'chirish
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Umumiy HTTP so'rov funksiyasi
  static Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (authenticated) {
      final token = await getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Tizimga qayta kiring');
      }

      headers['Authorization'] = 'Bearer $token';
    }

    final uri = Uri.parse('$baseUrl$endpoint');
    final encodedBody = body == null ? null : jsonEncode(body);

    late http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;
      case 'POST':
        response = await http.post(
          uri,
          headers: headers,
          body: encodedBody,
        );
        break;
      case 'PUT':
        response = await http.put(
          uri,
          headers: headers,
          body: encodedBody,
        );
        break;
      case 'DELETE':
        response = await http.delete(uri, headers: headers);
        break;
      default:
        throw Exception('Noto‘g‘ri HTTP so‘rov turi');
    }

    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return null;
      }
      throw Exception('Server xatoligi: ${response.statusCode}');
    }

    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      data = response.body;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    if (response.statusCode == 401) {
      await logout();
      throw Exception('Sessiya tugadi. Qayta tizimga kiring.');
    }

    if (response.statusCode == 403) {
      throw Exception('Bu amalni bajarishga ruxsatingiz yo‘q');
    }

    if (data is Map) {
      final message = data['message'] ??
          data['error'] ??
          data['detail'];

      if (message != null) {
        throw Exception(message.toString());
      }
    }

    throw Exception(
      'Server xatoligi: ${response.statusCode}',
    );
  }

  // RO'YXATDAN O'TISH
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final result = await _request(
      'POST',
      '/api/auth/register',
      body: {
        'fullName': fullName,
        'email': email,
        'password': password,
      },
    );

    return Map<String, dynamic>.from(result);
  }

  // TIZIMGA KIRISH
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await _request(
      'POST',
      '/api/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );

    final data = Map<String, dynamic>.from(result);
    final token = data['token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('Server JWT token yubormadi');
    }

    await saveToken(token.toString());

    return data;
  }

  // FOYDALANUVCHI PROFILI
  static Future<Map<String, dynamic>> getProfile() async {
    final result = await _request(
      'GET',
      '/api/auth/me',
      authenticated: true,
    );

    return Map<String, dynamic>.from(result);
  }

  // MAHSULOTLAR
  static Future<List<dynamic>> getProducts() async {
    final result = await _request(
      'GET',
      '/api/products',
    );

    return List<dynamic>.from(result);
  }

  // KATEGORIYALAR
  static Future<List<dynamic>> getCategories() async {
    final result = await _request(
      'GET',
      '/api/categories',
    );

    return List<dynamic>.from(result);
  }

  // SAVATCHANI OLISH
  static Future<Map<String, dynamic>> getCart() async {
    final result = await _request(
      'GET',
      '/api/cart',
      authenticated: true,
    );

    return Map<String, dynamic>.from(result);
  }

  // SAVATCHAGA MAHSULOT QO'SHISH
  static Future<Map<String, dynamic>> addToCart({
    required int productId,
    required int quantity,
  }) async {
    final result = await _request(
      'POST',
      '/api/cart/add',
      authenticated: true,
      body: {
        'productId': productId,
        'quantity': quantity,
      },
    );

    return Map<String, dynamic>.from(result);
  }

  // SAVATCHADAGI MIQDORNI O'ZGARTIRISH
  static Future<Map<String, dynamic>> updateCart({
    required int cartItemId,
    required int quantity,
  }) async {
    final result = await _request(
      'PUT',
      '/api/cart/update/$cartItemId',
      authenticated: true,
      body: {
        'quantity': quantity,
      },
    );

    return Map<String, dynamic>.from(result);
  }

  // SAVATCHADAN MAHSULOTNI O'CHIRISH
  static Future<Map<String, dynamic>> removeCart(
    int cartItemId,
  ) async {
    final result = await _request(
      'DELETE',
      '/api/cart/remove/$cartItemId',
      authenticated: true,
    );

    return Map<String, dynamic>.from(result);
  }

  // SAVATCHANI TOZALASH
  static Future<Map<String, dynamic>> clearCart() async {
    final result = await _request(
      'DELETE',
      '/api/cart/clear',
      authenticated: true,
    );

    return Map<String, dynamic>.from(result);
  }

  // BUYURTMA YARATISH
  static Future<Map<String, dynamic>> createOrder({
    required String deliveryAddress,
    required String phone,
  }) async {
    final result = await _request(
      'POST',
      '/api/orders',
      authenticated: true,
      body: {
        'deliveryAddress': deliveryAddress,
        'phone': phone,
      },
    );

    return Map<String, dynamic>.from(result);
  }

  // BUYURTMALAR TARIXI
  static Future<Map<String, dynamic>> getOrders() async {
    final result = await _request(
      'GET',
      '/api/orders',
      authenticated: true,
    );

    return Map<String, dynamic>.from(result);
  }

  // BITTA BUYURTMANI OLISH
  static Future<Map<String, dynamic>> getOrder(int orderId) async {
    final result = await _request(
      'GET',
      '/api/orders/$orderId',
      authenticated: true,
    );

    return Map<String, dynamic>.from(result);
  }

  // BUYURTMANI BEKOR QILISH
  static Future<Map<String, dynamic>> cancelOrder(
    int orderId,
  ) async {
    final result = await _request(
      'PUT',
      '/api/orders/$orderId/cancel',
      authenticated: true,
    );

    return Map<String, dynamic>.from(result);
  }


  // ================= ADMIN: MAHSULOTLAR =================

  static Future<dynamic> adminCreateProduct({
    required String name,
    required String description,
    required double price,
    required String imageUrl,
    required int stockQuantity,
    required int categoryId,
  }) async {
    return _request('POST', '/api/products',
      authenticated: true,
      body: {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'stockQuantity': stockQuantity,
        'category': {'id': categoryId},
      },
    );
  }

  static Future<dynamic> adminUpdateProduct({
    required int id,
    required String name,
    required String description,
    required double price,
    required String imageUrl,
    required int stockQuantity,
    required int categoryId,
  }) async {
    return _request('PUT', '/api/products/$id',
      authenticated: true,
      body: {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'stockQuantity': stockQuantity,
        'category': {'id': categoryId},
      },
    );
  }

  static Future<dynamic> adminDeleteProduct(int id) async {
    return _request('DELETE', '/api/products/$id',
      authenticated: true,
    );
  }

  // ================= ADMIN: KATEGORIYALAR =================

  static Future<dynamic> adminCreateCategory({
    required String name,
    required String imageUrl,
    required String description,
  }) async {
    return _request('POST', '/api/categories',
      authenticated: true,
      body: {
        'name': name,
        'imageUrl': imageUrl,
        'description': description,
      },
    );
  }

  static Future<dynamic> adminUpdateCategory({
    required int id,
    required String name,
    required String imageUrl,
    required String description,
  }) async {
    return _request('PUT', '/api/categories/$id',
      authenticated: true,
      body: {
        'name': name,
        'imageUrl': imageUrl,
        'description': description,
      },
    );
  }

  static Future<dynamic> adminDeleteCategory(int id) async {
    return _request('DELETE', '/api/categories/$id',
      authenticated: true,
    );
  }

  // ================= ADMIN: BUYURTMALAR =================

  static Future<Map<String, dynamic>> getAdminOrders() async {
    final result = await _request(
      'GET',
      '/api/admin/orders',
      authenticated: true,
    );
    return Map<String, dynamic>.from(result);
  }

  static Future<Map<String, dynamic>> adminUpdateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final result = await _request(
      'PUT',
      '/api/admin/orders/$orderId/status',
      authenticated: true,
      body: {'status': status},
    );
    return Map<String, dynamic>.from(result);
  }

}
