import 'dart:convert';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

/// Service for driver remarks API.
/// Backend router may be:
/// - POST /create, GET /driver/:driver_id (under /remark or /remarks)
/// - or under driver: GET /api/v1/driver/remarks, etc.
class RemarkService {
  static const String baseUrl = 'http://18.60.117.207/api/v1/remark';
  static const String baseUrlPlural = 'http://18.60.117.207/api/v1/remarks';
  static const String driverBaseUrl = 'http://18.60.117.207/api/v1/driver';

  final AuthService _auth = AuthService();

  Future<Map<String, dynamic>> _withAuthRequest(
    Future<http.Response> Function(String token) fn,
  ) async {
    try {
      final token = await _auth.getToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'message': 'Not logged in', 'data': []};
      }

      final res = await fn(token).timeout(const Duration(seconds: 15));
      final body = res.body.trim();
      if (body.isEmpty) {
        return {
          'success': false,
          'message': 'Empty response from server (${res.statusCode})',
          'data': [],
        };
      }
      // Backend may return HTML (e.g. 404 page) instead of JSON
      final lower = body.toLowerCase();
      if (lower.startsWith('<!') || lower.contains('<html')) {
        return {
          'success': false,
          'message': res.statusCode == 404
              ? 'Remarks endpoint not found. Check API base URL.'
              : 'Server returned an error page (${res.statusCode})',
          'data': [],
        };
      }

      dynamic decoded;
      try {
        decoded = jsonDecode(body);
      } catch (_) {
        return {
          'success': false,
          'message': 'Invalid response format from server',
          'data': [],
        };
      }

      if (res.statusCode >= 200 && res.statusCode < 300) {
        if (decoded is Map<String, dynamic>) {
          final data = decoded['data'] ?? decoded['remarks'] ?? decoded;
          return {
            'success': decoded['success'] == true || true,
            'message': decoded['message'],
            'data': data is List ? data : (data is Map ? [data] : []),
          };
        }
        if (decoded is List) {
          return {'success': true, 'data': decoded, 'message': null};
        }
      }

      final map = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};
      final msg = map['message']?.toString() ?? 'Failed with ${res.statusCode}';
      final err = map['error']?.toString();
      return {
        'success': false,
        'message': err != null && err.isNotEmpty ? '$msg: $err' : msg,
        'data': [],
      };
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e', 'data': []};
    }
  }

  /// Send driver_id as number if numeric (backend/DB often expect integer FK).
  static dynamic _driverIdAsJson(String driverId) {
    final id = driverId.toString().trim();
    final num = int.tryParse(id);
    return num != null ? num : id;
  }

  /// Create a new remark for the current driver.
  Future<Map<String, dynamic>> createRemark({
    required String date,
    required String vehicleNumber,
    required String remark,
    required String driverId,
  }) async {
    return _withAuthRequest(
      (token) => http.post(
        Uri.parse('$baseUrl/create'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'date': date,
          'vehicle_number': vehicleNumber,
          'remark': remark,
          'remarks': remark,
          'driver_id': _driverIdAsJson(driverId),
        }),
      ),
    );
  }

  /// Get remarks for a driver. Tries [baseUrl] first; use [usePluralBase] true to try /remarks.
  Future<Map<String, dynamic>> getRemarksByDriverId(
    String driverId, {
    bool usePluralBase = false,
  }) async {
    final id = driverId.toString().trim();
    if (id.isEmpty) {
      return {'success': false, 'message': 'Driver id is required', 'data': []};
    }
    final base = usePluralBase ? baseUrlPlural : baseUrl;
    return _withAuthRequest(
      (token) => http.get(
        Uri.parse('$base/driver/$id'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  /// Try GET remarks from driver API (e.g. /api/v1/driver/remarks?driver_id=).
  Future<Map<String, dynamic>> getRemarksFromDriverBase(String driverId) async {
    final id = driverId.toString().trim();
    if (id.isEmpty) {
      return {'success': false, 'message': 'Driver id is required', 'data': []};
    }
    return _withAuthRequest(
      (token) => http.get(
        Uri.parse('$driverBaseUrl/remarks').replace(queryParameters: {'driver_id': id}),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  /// GET /api/v1/driver/:did/remarks - driver-scoped route (use driver auth, not admin).
  Future<Map<String, dynamic>> getRemarksFromDriverPath(String driverId) async {
    final id = driverId.toString().trim();
    if (id.isEmpty) {
      return {'success': false, 'message': 'Driver id is required', 'data': []};
    }
    return _withAuthRequest(
      (token) => http.get(
        Uri.parse('$driverBaseUrl/$id/remarks'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }
}
