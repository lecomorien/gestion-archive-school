import 'dart:convert';
import 'package:http/http.dart' as http;

class StripeService {
  static const String baseUrl = String.fromEnvironment('BACKEND_URL', defaultValue: 'http://localhost:8080');

  Future<String> createCheckoutSession(String userId, String offreId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/create-checkout-session'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'offreId': offreId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['sessionId'];
    } else {
      throw Exception('Erreur lors de la création de la session: ${response.body}');
    }
  }
}