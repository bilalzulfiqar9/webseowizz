// services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://152.53.82.172:4000/api/v1/delivery-riders';
  static String accessToken = '';

  // Enable debug logging
  static bool debugMode = true;

  static void _log(String message) {
    if (debugMode) {
      print('[API Service] $message');
    }
  }

  static Future<void> login() async {
    try {
      _log('Attempting login...');
      final response = await http.post(
        Uri.parse('http://152.53.82.172:4000/api/v1/users/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': 'rider2@mailsac.com',
          'password': '700984',
          'requestFrom': 'mobile'
        }),
      ).timeout(const Duration(seconds: 10));

      _log('Login response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        
        // Corrected token extraction - looking in data.accessToken
        accessToken = body['data']?['accessToken'] ?? '';
        
        if (accessToken.isEmpty) {
          throw Exception('Login succeeded but no accessToken found in response data');
        }
        
        _log('Login successful. Token: ${accessToken.substring(0, 10)}...');
      } else {
        throw Exception('Login failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      _log('Login error: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> getCurrentOrders() async {
    try {
      if (accessToken.isEmpty) {
        throw Exception('No access token available');
      }

      _log('Fetching current orders...');
      final response = await http.get(
        Uri.parse('$baseUrl/current-orders'),
        headers: {'Authorization': 'Bearer $accessToken'},
      ).timeout(const Duration(seconds: 10));

      _log('Current orders response: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      _log('Current orders error: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> getCancelledOrders(int page, int limit) async {
    try {
      if (accessToken.isEmpty) {
        throw Exception('No access token available');
      }

      _log('Fetching cancelled orders (page $page, limit $limit)...');
      final response = await http.get(
        Uri.parse('$baseUrl/cancelled-orders?page=$page&limit=$limit'),
        headers: {'Authorization': 'Bearer $accessToken'},
      ).timeout(const Duration(seconds: 10));

      _log('Cancelled orders response: ${response.statusCode}');
      return _handleResponse(response);
    } catch (e) {
      _log('Cancelled orders error: $e');
      rethrow;
    }
  }

  static Future<void> updateOrderStatus({
    required String orderId,
    required String status,
    String cancelReason = '',
    String location = '',
    String duration = '',
  }) async {
    try {
      if (accessToken.isEmpty) {
        throw Exception('No access token available');
      }

      _log('Updating order $orderId status to $status...');
      final response = await http.patch(
        Uri.parse('$baseUrl/orders/$orderId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          'status': status,
          'cancelReason': cancelReason,
          'location': location,
          'duration': duration
        }),
      ).timeout(const Duration(seconds: 10));

      _log('Update status response: ${response.statusCode} - ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to update status: ${response.statusCode}');
      }
    } catch (e) {
      _log('Update status error: $e');
      rethrow;
    }
  }

  static List<dynamic> _handleResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body);
      _log('Response data: ${body['data']?.length ?? 0} items');
      return body['data'] ?? [];
    } else {
      throw Exception('API Error: ${response.statusCode} - ${response.body}');
    }
  }
}