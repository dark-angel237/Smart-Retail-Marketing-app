import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // For browser testing - use localhost
  static const String baseUrl = "http://localhost:3000";

  // For Android emulator - use your IP
  // static const String baseUrl = "http://192.168.43.22:3000";

  static final http.Client client = http.Client();

  static Future<List<dynamic>> getStores() async {
    print('🌐 Attempting to fetch stores from: $baseUrl/stores');

    try {
      final response = await client
          .get(Uri.parse('$baseUrl/stores'))
          .timeout(const Duration(seconds: 10));

      print('📡 Response status: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        // Your server returns {success: true, data: [...]}
        // So we need to extract the 'data' array
        if (jsonResponse['success'] == true && jsonResponse['data'] is List) {
          final data = jsonResponse['data'];
          print('✅ Successfully loaded ${data.length} stores');
          return data;
        } else {
          throw Exception('Invalid response format from server');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } on FormatException catch (e) {
      throw Exception('Invalid JSON response: $e');
    } catch (e) {
      print('❌ Network error: $e');
      throw Exception('Cannot connect to server. Please check if the backend is running.');
    }
  }

  static Future<List<dynamic>> getPromotions() async {
    try {
      final response = await client
          .get(Uri.parse('$baseUrl/promotions'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true && jsonResponse['data'] is List) {
          return jsonResponse['data'];
        } else {
          throw Exception('Invalid response format from server');
        }
      } else {
        throw Exception('Failed to load promotions');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<List<dynamic>> getNearbyStores(double lat, double lng) async {
    try {
      final response = await client
          .get(Uri.parse('$baseUrl/nearby-stores?lat=$lat&lng=$lng'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true && jsonResponse['data'] is List) {
          return jsonResponse['data'];
        } else {
          throw Exception('Invalid response format from server');
        }
      } else {
        throw Exception('Failed to load nearby stores');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}