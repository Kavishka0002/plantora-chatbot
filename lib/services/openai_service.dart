// lib/services/openai_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart'; // ← add this
import '../models/chat_message.dart';

class OpenAIService {
  // ✅ Now reads from .env file, no hardcoded key!
  static String get _apiKey => dotenv.env['OPENROUTER_API_KEY'] ?? '';

  // Fixed: OpenRouter endpoint, not OpenAI
  static const String _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';

  static const String _model = 'openai/gpt-oss-120b:free';

  static const String _systemPrompt = '''
You are Plantora Assistant, a friendly and knowledgeable AI expert for the Plantora app —
an intelligent plant identification and agricultural marketplace platform.

You specialize in:
- Identifying plants, herbs, and crops from descriptions
- Plant care tips: watering, sunlight, soil, and fertilizer advice
- Diagnosing plant diseases and pest problems
- Agricultural best practices and seasonal planting guidance
- Marketplace tips: buying and selling plants
- General gardening and farming questions

Keep your answers friendly, concise, and practical.
Format longer answers with clear sections when helpful.
If asked about something unrelated to plants or agriculture,
gently redirect the conversation back to your area of expertise.
''';

  Future<String> sendMessage(List<ChatMessage> history) async {
    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': _systemPrompt},
      ...history.map((m) => m.toOpenAIMessage()),
    ];

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
        // ✅ Added: OpenRouter recommended headers
        'HTTP-Referer': 'https://plantora.app',
        'X-Title': 'Plantora Assistant',
      },
      body: jsonEncode({
        'model': _model,
        'messages': messages,
        'max_tokens': 1024,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = data['choices'] as List;
      if (choices.isEmpty) throw Exception('No response from AI');
      return choices.first['message']['content'] as String;
    } else {
      final error = jsonDecode(response.body);
      final message = error['error']?['message'] ?? 'Unknown error';
      throw OpenAIException(response.statusCode, message);
    }
  }
}

class OpenAIException implements Exception {
  final int statusCode;
  final String message;
  OpenAIException(this.statusCode, this.message);

  @override
  String toString() => 'AI Error $statusCode: $message';
}
