import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:8000';

  static Future<bool> revisedPrediction(String projectId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/predict-project/$projectId'),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      Get.log('[ApiService] Error: $e');
      return false;
    }
  }
}