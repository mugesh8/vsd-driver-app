import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

/// Service for fuel expense API.
/// Assumes fuel expense routes are mounted at /api/v1/fuel-expense (same host as driver API).
class FuelExpenseService {
  static const String baseUrl = 'http://18.60.117.207/api/v1/fuel-expense';
  final AuthService _auth = AuthService();

  Future<String?> _authHeaders() async {
    final token = await _auth.getToken();
    if (token == null || token.isEmpty) return null;
    return 'Bearer $token';
  }

  /// Create a new fuel expense. Body should match backend validateFuelExpense.
  Future<Map<String, dynamic>> createFuelExpense({
    required String date,
    required String fuelType,
    required String bunkName,
    required String vehicleNumber,
    required double unitPrice,
    required double litre,
    double? totalAmount,
    String? driverId,
  }) async {
    try {
      final auth = await _authHeaders();
      if (auth == null) {
        return {'success': false, 'message': 'Not logged in'};
      }
      final body = {
        'date': date,
        'fuel_type': fuelType,
        // Backend expects this exact field name:
        // validator: body('petrol_bunk_name')
        'petrol_bunk_name': bunkName,
        'vehicle_number': vehicleNumber,
        'unit_price': unitPrice,
        'litre': litre,
        if (totalAmount != null) 'total_amount': totalAmount,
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
            data['message'] ?? data['error'] ?? 'Failed to create expense',
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get fuel expenses for the current driver.
  Future<Map<String, dynamic>> getFuelExpensesByDriverId(
    String driverId,
  ) async {
    try {
      final auth = await _authHeaders();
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
        final list = data['data'] ?? data['expenses'] ?? data;
        return {'success': true, 'data': list is List ? list : []};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to load expenses',
        'data': [],
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error', 'data': []};
    }
  }

  /// Get fuel expenses by date range. Query params: start_date, end_date (YYYY-MM-DD).
  Future<Map<String, dynamic>> getFuelExpensesByDateRange({
    required String startDate,
    required String endDate,
  }) async {
    try {
      final auth = await _authHeaders();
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
        final list = data['data'] ?? data['expenses'] ?? data;
        return {'success': true, 'data': list is List ? list : []};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to load expenses',
        'data': [],
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error', 'data': []};
    }
  }

  /// Get fuel expense statistics.
  Future<Map<String, dynamic>> getFuelExpenseStats() async {
    try {
      final auth = await _authHeaders();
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
