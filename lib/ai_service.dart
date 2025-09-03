import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  final String apiKey =
      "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"; // 🔒 Store securely

  Future<String> askAI(String prompt) async {
    final response = await http.post(
      Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $apiKey",
        "HTTP-Referer": "http://localhost:3000", // or your app domain
        "X-Title": "Bangla Books App",
      },
      body: jsonEncode({
        "model": "openai/gpt-4o-mini", // pick a model from OpenRouter list
        "messages": [
          {"role": "user", "content": prompt},
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["choices"][0]["message"]["content"];
    } else {
      throw Exception("AI request failed: ${response.body}");
    }
  }
}
