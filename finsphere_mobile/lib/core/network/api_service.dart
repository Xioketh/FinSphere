import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Thanks to 'adb reverse', 127.0.0.1 routes perfectly to your PC's localhost
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  // 1. Fetch ML Recommendations
  Future<Map<String, dynamic>> getRecommendations({
    required double income,
    required String goal,
    required String risk,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/recommend'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'income_lkr': income,
        'savings_goal': goal,
        'risk_preference': risk,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load recommendations from AI engine.');
    }
  }

  // 2. Fetch NLP Chatbot Response
  Future<String> sendChatMessage(String message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'message': message}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['response'];
    } else {
      throw Exception('Failed to connect to FinSphere Assistant.');
    }
  }
}