import 'dart:convert';
import 'package:http/http.dart' as http;

class GemmaService {
  static final _url = Uri.parse(
    'https://script.google.com/macros/s/AKfycbwU4Ju2mfBL1u8ySACKAJ54Zd5MAa_zL1MjpFwLB6P1GJkQjh6A-LOErOvClaqzHPlhHQ/exec',
  );

  /// Sends the prompt to Gemma via n8n + Apps Script
  static Future<bool> sendPromptToGemma(String id, String promptText) async {
    try {
      final response = await http.post(
        _url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id, "input": promptText}),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print(
          "❌ Failed to send prompt: ${response.statusCode} - ${response.body}",
        );
        return false;
      }
    } catch (e) {
      print("❌ Exception while sending prompt: $e");
      return false;
    }
  }

  /// Polls and fetches Gemma's response
  static Future<String?> fetchGemmaResponse(String id) async {
    try {
      final response = await http.get(
        _url.replace(queryParameters: {"id": id}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response']?.toString();
      } else {
        print(
          "❌ Failed to fetch response: ${response.statusCode} - ${response.body}",
        );
        return null;
      }
    } catch (e) {
      print("❌ Exception while fetching response: $e");
      return null;
    }
  }
}
