import 'dart:convert';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

/// Service to mirror the React driver airport deliveries logic:
/// - GET all orders
/// - For each order, GET its order-assignment
class OrderService {
  // Adjust this if your orders API is mounted elsewhere.
  static const String ordersBaseUrl = 'http://18.60.117.207/api/v1/orders';

  final AuthService _auth = AuthService();

  Future<List<dynamic>> getAllOrders() async {
    final token = await _auth.getToken();
    if (token == null || token.isEmpty) return [];

    final res = await http
        .get(
          Uri.parse(ordersBaseUrl),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 20));

    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      final data = decoded['data'] ?? decoded['orders'] ?? decoded;
      return data is List ? data : [];
    }
    return [];
  }

  Future<Map<String, dynamic>?> getOrderAssignment(String orderId) async {
    final token = await _auth.getToken();
    if (token == null || token.isEmpty) return null;

    final base = AuthService.orderAssignmentBaseUrl;
    final res = await http
        .get(
          Uri.parse('$base/$orderId'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 20));

    if (res.statusCode != 200) return null;
    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic> && decoded['success'] == true) {
      final data = decoded['data'];
      if (data is Map<String, dynamic>) return data;
    }
    return null;
  }
}
