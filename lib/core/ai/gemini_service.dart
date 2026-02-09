import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class GeminiService {
  GeminiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  bool get isConfigured {
    final key = dotenv.env['GEMINI_API_KEY']?.trim();
    return key != null && key.isNotEmpty;
  }

  Future<String> sendPrompt(String prompt) async {
    final key = dotenv.env['GEMINI_API_KEY']?.trim();
    if (key == null || key.isEmpty) {
      throw Exception('GEMINI_API_KEY no configurada');
    }

    final apiVersion =
        (dotenv.env['GEMINI_API_VERSION']?.trim().isNotEmpty ?? false)
        ? dotenv.env['GEMINI_API_VERSION']!.trim()
        : 'v1';

    final model = (dotenv.env['GEMINI_MODEL']?.trim().isNotEmpty ?? false)
        ? dotenv.env['GEMINI_MODEL']!.trim()
        : 'gemini-1.5-flash';

    final normalizedModel = _normalizeModelName(model);
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/$apiVersion/models/$normalizedModel:generateContent?key=$key',
    );

    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': prompt},
            ],
          },
        ],
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final retried = await _retryWithFirstAvailableModel(
        key: key,
        apiVersion: apiVersion,
        prompt: prompt,
        originalResponse: response,
      );
      if (retried != null) {
        return retried;
      }
      throw Exception('Gemini error ${response.statusCode}: ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = body['candidates'] as List<dynamic>?;
    final first = candidates?.isNotEmpty == true
        ? candidates!.first as Map<String, dynamic>
        : null;
    final content = first?['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    final text = parts?.isNotEmpty == true
        ? (parts!.first as Map<String, dynamic>)['text'] as String?
        : null;

    return text ?? 'Sin respuesta';
  }

  String _normalizeModelName(String model) {
    final trimmed = model.trim();
    if (trimmed.startsWith('models/')) {
      return trimmed.substring('models/'.length);
    }
    return trimmed;
  }

  Future<String?> _retryWithFirstAvailableModel({
    required String key,
    required String apiVersion,
    required String prompt,
    required http.Response originalResponse,
  }) async {
    if (originalResponse.statusCode != 404) {
      return null;
    }

    final listUri = Uri.parse(
      'https://generativelanguage.googleapis.com/$apiVersion/models?key=$key',
    );
    final listResponse = await _client.get(listUri);
    if (listResponse.statusCode < 200 || listResponse.statusCode >= 300) {
      return null;
    }

    final listBody = jsonDecode(listResponse.body) as Map<String, dynamic>;
    final models = listBody['models'] as List<dynamic>?;
    if (models == null || models.isEmpty) {
      return null;
    }

    String? candidateName;
    for (final item in models) {
      final modelMap = item as Map<String, dynamic>;
      final methods = modelMap['supportedGenerationMethods'] as List<dynamic>?;
      if (methods != null && methods.contains('generateContent')) {
        candidateName = modelMap['name'] as String?;
        if (candidateName != null && candidateName.isNotEmpty) {
          break;
        }
      }
    }

    if (candidateName == null || candidateName.isEmpty) {
      return null;
    }

    final normalized = _normalizeModelName(candidateName);
    final retryUri = Uri.parse(
      'https://generativelanguage.googleapis.com/$apiVersion/models/$normalized:generateContent?key=$key',
    );
    final retryResponse = await _client.post(
      retryUri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': prompt},
            ],
          },
        ],
      }),
    );

    if (retryResponse.statusCode < 200 || retryResponse.statusCode >= 300) {
      return null;
    }

    final body = jsonDecode(retryResponse.body) as Map<String, dynamic>;
    final candidates = body['candidates'] as List<dynamic>?;
    final first = candidates?.isNotEmpty == true
        ? candidates!.first as Map<String, dynamic>
        : null;
    final content = first?['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    final text = parts?.isNotEmpty == true
        ? (parts!.first as Map<String, dynamic>)['text'] as String?
        : null;

    return text ?? 'Sin respuesta';
  }
}
