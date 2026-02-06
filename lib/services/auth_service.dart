import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://18.60.117.207/api/v1/driver';

  /// Base URL for order-assignment API (GET /driver/:driverId = getOrdersByDriverId).
  /// Change if your router is mounted elsewhere (e.g. /api/v1/orders).
  static const String orderAssignmentBaseUrl =
      'http://18.60.117.207/api/v1/order-assignment';

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['token'] != null) {
          await _saveToken(data['token']);
        }
        if (data['data'] != null) {
          await _saveDriverInfo(data['data']);
        }
        return {'success': true, 'data': data};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> _saveDriverInfo(Map<String, dynamic> driver) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('driver_name', driver['driver_name'] ?? 'Driver');
    await prefs.setString(
      'driver_id',
      driver['driver_id']?.toString() ?? 'N/A',
    );
    await prefs.setString('did', driver['did']?.toString() ?? '0');
  }

  Future<Map<String, String>> getDriverInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString('driver_name') ?? 'Driver',
      'id': prefs.getString('driver_id') ?? 'N/A',
      'did': prefs.getString('did') ?? '0',
    };
  }

  Future<Map<String, dynamic>> getProfile(String did) async {
    try {
      final token = await getToken();
      final response = await http
          .get(
            Uri.parse('$baseUrl/profile/$did'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': 'Failed to load profile'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  Future<Map<String, dynamic>> updateProfile(
    String did,
    Map<String, dynamic> profileData,
  ) async {
    try {
      final token = await getToken();
      final response = await http
          .put(
            Uri.parse('$baseUrl/$did'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(profileData),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Failed to update profile',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  Future<Map<String, dynamic>> getAssignedOrders(String driverId) async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'message': 'Not logged in'};
      }
      final response = await http
          .get(
            Uri.parse('$baseUrl/orders/assigned/$driverId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      final body = response.body.trim();
      // Server may return HTML (404 page, login page, etc.) instead of JSON
      if (body.isEmpty) {
        return {
          'success': false,
          'message': 'Empty response from server (${response.statusCode})',
        };
      }
      if (body.toLowerCase().startsWith('<!doctype') ||
          body.toLowerCase().startsWith('<html') ||
          body.startsWith('<')) {
        return {
          'success': false,
          'message':
              'Server returned a page instead of data. The assigned orders URL may be wrong or the API may not be available. (${response.statusCode})',
        };
      }

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        return {
          'success': false,
          'message': 'Invalid response format from server',
        };
      }

      if (response.statusCode == 200) {
        if (decoded is List) {
          return {'success': true, 'data': decoded};
        }
        if (decoded is Map<String, dynamic>) {
          final data = decoded;
          dynamic list =
              data['data'] ?? data['orders'] ?? data['assigned_orders'];
          return {'success': true, 'data': list is List ? list : []};
        }
        return {'success': true, 'data': []};
      }

      // Non-200: try to read error message from JSON
      final data = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};
      final message =
          data['message']?.toString() ??
          data['error']?.toString() ??
          data['msg']?.toString();
      if (message != null && message.isNotEmpty) {
        return {'success': false, 'message': message};
      }
      return {
        'success': false,
        'message': 'Failed to load assigned orders (${response.statusCode})',
      };
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('FormatException') && msg.contains('<!DOCTYPE')) {
        return {
          'success': false,
          'message':
              'Server returned a page instead of JSON. Check that the assigned orders API URL is correct and the backend is running.',
        };
      }
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  /// Fetches orders assigned to a driver (for driver app).
  /// Backend: GET /driver/:driverId (getOrdersByDriverId) – must be before /:orderId.
  Future<Map<String, dynamic>> getOrdersByDriverId(String driverId) async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'message': 'Not logged in'};
      }
      final url = '$orderAssignmentBaseUrl/driver/$driverId';
      final response = await http
          .get(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      final body = response.body.trim();
      if (body.isEmpty) {
        return {
          'success': false,
          'message': 'Empty response from server (${response.statusCode})',
        };
      }
      if (body.toLowerCase().startsWith('<!doctype') ||
          body.toLowerCase().startsWith('<html') ||
          body.startsWith('<')) {
        return {
          'success': false,
          'message':
              'Server returned a page instead of data. Check API URL. (${response.statusCode})',
        };
      }

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        return {
          'success': false,
          'message': 'Invalid response format from server',
        };
      }

      if (response.statusCode == 200) {
        // 1) Top-level array: [ {...}, {...} ]
        if (decoded is List) {
          return {'success': true, 'data': decoded};
        }

        // 2) Object: often { success, data: [...] } or { success, data: { ...singleAssignment... } }
        if (decoded is Map<String, dynamic>) {
          final root = decoded;
          final payload =
              root['data'] ?? root['orders'] ?? root['assignments'] ?? root;

          // 2a) data: [ ... ]
          if (payload is List) {
            return {'success': true, 'data': payload};
          }

          // 2b) data: { ...single assignment object... }
          if (payload is Map<String, dynamic>) {
            return {
              'success': true,
              'data': [payload],
            };
          }

          return {'success': true, 'data': []};
        }

        return {'success': true, 'data': []};
      }

      final data = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};
      final message =
          data['message']?.toString() ??
          data['error']?.toString() ??
          data['msg']?.toString();
      if (message != null && message.isNotEmpty) {
        return {'success': false, 'message': message};
      }
      return {
        'success': false,
        'message': 'Failed to load orders (${response.statusCode})',
      };
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('FormatException') && msg.contains('<!DOCTYPE')) {
        return {
          'success': false,
          'message':
              'Server returned a page instead of JSON. Check the order-assignment API URL.',
        };
      }
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  /// Fetches only box/airport (Line Airport) orders assigned to this driver.
  /// Uses assigned orders API and filters by box/airport type or stage3.
  Future<Map<String, dynamic>> getBoxOrders(String driverId) async {
    try {
      final result = await getAssignedOrders(driverId);
      if (result['success'] != true || result['data'] == null) {
        return result;
      }
      final list = List<Map<String, dynamic>>.from(result['data'] as List);
      final boxOrders = list.where((o) {
        final type = (o['order_type'] ?? o['orderType'] ?? '')
            .toString()
            .toLowerCase();
        final grade = (o['grade'] ?? '').toString().toLowerCase();
        final orderType = (o['type'] ?? '').toString().toLowerCase();
        final hasStage3 =
            o['stage3_assignment'] != null ||
            o['stage3_assigned_driver_id'] != null;
        return type.contains('box') ||
            type.contains('airport') ||
            grade.contains('box') ||
            orderType.contains('box') ||
            orderType.contains('airport') ||
            hasStage3;
      }).toList();
      return {'success': true, 'data': boxOrders};
    } catch (e) {
      return {'success': false, 'message': 'Connection error', 'data': []};
    }
  }

  /// Fetches only local-grade orders assigned to the current driver (via auth).
  /// Backend: GET /api/v1/local-order with authMiddleware.
  Future<Map<String, dynamic>> getLocalOrders() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'message': 'Not logged in', 'data': []};
      }
      const localOrderBaseUrl = 'http://18.60.117.207/api/v1/local-order';
      final response = await http
          .get(
            Uri.parse(localOrderBaseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : <String, dynamic>{};
        final list = data['data'] ?? data['orders'] ?? data;
        return {'success': true, 'data': list is List ? list : []};
      }
      final err = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};
      return {
        'success': false,
        'message': err['message'] ?? 'Failed to load local orders',
        'data': [],
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error', 'data': []};
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('driver_name');
    await prefs.remove('driver_id');
    await prefs.remove('did');
  }
}
