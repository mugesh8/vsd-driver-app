import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

/// Service for Start/End KM (excess KM) API.
/// Assumes routes are mounted at /api/v1/excess-km (same host as driver API).
class ExcessKmService {
  static const String baseUrl = 'http://18.60.117.207/api/v1/excess-km';
  final AuthService _auth = AuthService();

  Future<String?> _authHeader() async {
    final token = await _auth.getToken();
    if (token == null || token.isEmpty) return null;
    return 'Bearer $token';
  }

  /// Create a new Start/End KM record. Body should match backend validateExcessKM.
  Future<Map<String, dynamic>> createExcessKM({
    required String date,
    required double startKm,
    required double endKm,
    String? driverId,
  }) async {
    try {
      final auth = await _authHeader();
      if (auth == null) {
        return {'success': false, 'message': 'Not logged in'};
      }
      final kilometers = endKm - startKm;
      // TODO: adjust amount calculation if backend expects different logic.
      final amount = kilometers;

      final body = {
        'date': date,
        'start_km': startKm,
        'end_km': endKm,
        'kilometers': kilometers,
        'amount': amount,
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

      // Try to surface a useful backend validation message,
      // falling back to raw response details if needed.
      String message = 'Failed to create record';
      if (data is Map<String, dynamic>) {
        message =
            data['message']?.toString() ??
            data['error']?.toString() ??
            data['errors']?.toString() ??
            message;
      } else if (response.body.isNotEmpty) {
        message = 'Failed (${response.statusCode}): ${response.body}';
      } else {
        message = 'Failed with status ${response.statusCode}';
      }

      return {'success': false, 'message': message};
    } catch (e) {
      return {'success': false, 'message': 'Connection error'};
    }
  }

  /// Get Start/End KM records for the given driver.
  Future<Map<String, dynamic>> getExcessKMsByDriverId(String driverId) async {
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
        final list =
            data['data'] ?? data['excess_kms'] ?? data['records'] ?? data;
        return {'success': true, 'data': list is List ? list : []};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to load records',
        'data': [],
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error', 'data': []};
    }
  }
}
