import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

/// Service for advance payment API.
/// Assumes advance pay routes are mounted at /api/v1/advance-pay (same host as driver API).
class AdvancePayService {
  static const String baseUrl = 'http://18.60.117.207/api/v1/advance-pay';
  final AuthService _auth = AuthService();

  Future<String?> _authHeader() async {
    final token = await _auth.getToken();
    if (token == null || token.isEmpty) return null;
    return 'Bearer $token';
  }

  /// Create a new advance payment. Body should match backend validateAdvancePay.
  Future<Map<String, dynamic>> createAdvancePay({
    required String date,
    required double amount,
    String? driverId,
  }) async {
    try {
      final auth = await _authHeader();
      if (auth == null) {
        return {'success': false, 'message': 'Not logged in'};
      }
      final body = {
        'date': date,
        // Backend validator: body('advance_amount')
        'advance_amount': amount,
        if (driverId != null && driverId.isNotEmpty) 'driver_id': driverId,
      };
      final response = await http
          .post(
            Uri.parse('$baseUrl/create'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': auth,
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final data = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'data': data};
      }
      return {
        'success': false,
        'message':
            data['message'] ?? data['error'] ?? 'Failed to create advance pay',
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get advance payments for the given driver.
  Future<Map<String, dynamic>> getAdvancePaysByDriverId(String driverId) async {
    try {
      final auth = await _authHeader();
      if (auth == null) {
        return {'success': false, 'message': 'Not logged in', 'data': []};
      }
      final response = await http
          .get(
            Uri.parse('$baseUrl/driver/$driverId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': auth,
            },
          )
          .timeout(const Duration(seconds: 15));

      final data = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};
      if (response.statusCode == 200) {
        final list = data['data'] ?? data['advance_pays'] ?? data;
        return {'success': true, 'data': list is List ? list : []};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to load advance payments',
        'data': [],
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error', 'data': []};
    }
  }

  /// Get advance payments by date range.
  Future<Map<String, dynamic>> getAdvancePaysByDateRange({
    required String startDate,
    required String endDate,
  }) async {
    try {
      final auth = await _authHeader();
      if (auth == null) {
        return {'success': false, 'message': 'Not logged in', 'data': []};
      }
      final uri = Uri.parse('$baseUrl/date-range').replace(
        queryParameters: {'start_date': startDate, 'end_date': endDate},
      );
      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': auth,
            },
          )
          .timeout(const Duration(seconds: 15));

      final data = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};
      if (response.statusCode == 200) {
        final list = data['data'] ?? data['advance_pays'] ?? data;
        return {'success': true, 'data': list is List ? list : []};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to load advance payments',
        'data': [],
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error', 'data': []};
    }
  }

  /// Get advance payment statistics.
  Future<Map<String, dynamic>> getAdvancePayStats() async {
    try {
      final auth = await _authHeader();
      if (auth == null) {
        return {'success': false, 'message': 'Not logged in'};
      }
      final response = await http
          .get(
            Uri.parse('$baseUrl/stats'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': auth,
            },
          )
          .timeout(const Duration(seconds: 15));

      final data = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to load stats',
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }
}
