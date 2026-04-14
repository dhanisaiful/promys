import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdsConfigService {
  static const _url =
      'https://jsteamdeveloper.com/zoomnight/ads_config.json';

  static const _keyShowAds = 'show_ads';

  /// Default fallback (offline-safe)
  static bool get defaultShowAds => true;

  /// 🔹 Fetch from network and cache result
  /// 🔹 NEVER throws
  static Future<void> fetchAndCache() async {
    try {
      final res = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final bool showAds = json['show_ads'] == true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_keyShowAds, showAds);
      }
    } catch (_) {
      // Fail silently – cached/default will be used
    }
  }

  /// 🔹 Read cached value only (startup-safe)
  static Future<bool> getShowAds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyShowAds) ?? defaultShowAds;
  }
}
