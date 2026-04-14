import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PromptService {
  static const String url =
      'https://jsteamdeveloper.com/promys/prompt_data.json';

  static const _cacheKey = 'home_cache';

  static Future<Map<String, dynamic>> fetchJson() async {
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // 🔥 Save cache
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_cacheKey, response.body);

        return json.decode(response.body);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      // 🔥 Fallback to cache
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_cacheKey);

      if (cached != null) {
        return json.decode(cached);
      }

      throw Exception('No internet & no cache');
    }
  }
}