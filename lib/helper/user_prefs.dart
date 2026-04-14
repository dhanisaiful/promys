import 'package:shared_preferences/shared_preferences.dart';

class UserPrefs {
  static SharedPreferences? _preferences;

  static const _keyStatusUser = 'statusUser';
  static const _keyCredit = 'credit';
  static const _keyCounter = 'counter';
  static const _keyTimer = 'timer';
  static const _keyCapture = 'capture';
  static const _keyCameraExitCount = 'camera_exit';
  static const _keyStatusOnBoarding = 'isOnboardingDone';
  static const String _copyCountKey = 'copy_count';
  static const String _lastAdTimeKey = 'last_ad_time';
  static const String _tapCountKey = 'tap_prompt_count';

  static Future init() async =>
      _preferences = await SharedPreferences.getInstance();

  static Future setStatusUser(bool statusUser) async =>
      await _preferences!.setBool(_keyStatusUser, statusUser);

  static bool? getStatusUser() => _preferences!.getBool(_keyStatusUser);

  static Future setCredit(int credit) async =>
      await _preferences!.setInt(_keyCredit, credit);

  static int? getCredit() => _preferences!.getInt(_keyCredit);

  static Future setCounter(int counter) async =>
      await _preferences!.setInt(_keyCounter, counter);

  static int? getCounter() => _preferences!.getInt(_keyCounter);

  static Future setTimer(int timer) async =>
      await _preferences!.setInt(_keyTimer, timer);

  static int? getTimer() => _preferences!.getInt(_keyTimer);

  static Future setCapture(int capture) async =>
      await _preferences!.setInt(_keyCapture, capture);

  static int? getCapture() => _preferences!.getInt(_keyCapture);

  static Future setCameraExitCount(int exit) async =>
      await _preferences!.setInt(_keyCameraExitCount, exit);

  static int? getCameraExitCount() => _preferences!.getInt(_keyCameraExitCount);

  static Future setStatusOnBoarding(bool statusOnBoarding) async =>
      await _preferences!.setBool(_keyStatusOnBoarding, statusOnBoarding);

  static bool? getStatusOnBoarding() =>
      _preferences!.getBool(_keyStatusOnBoarding) ?? false;

  /// 🔹 Get Copy Count
  static int getCopyCount() {
    return _preferences!.getInt(_copyCountKey) ?? 0;
  }

  /// 🔹 Set Copy Count
  static Future<void> setCopyCount(int value) async {
    await _preferences!.setInt(_copyCountKey, value);
  }

  /// 🔹 Get Last Ad Time
  static DateTime? getLastAdTime() {
    final millis = _preferences!.getInt(_lastAdTimeKey);
    if (millis == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  /// 🔹 Set Last Ad Time
  static Future<void> setLastAdTime(DateTime time) async {
    await _preferences!.setInt(_lastAdTimeKey, time.millisecondsSinceEpoch);
  }

  /// 🔹 Get Tap Count
  static int getTapCount() {
    return _preferences!.getInt(_tapCountKey) ?? 0;
  }

  /// 🔹 Set Tap Count
  static Future<void> setTapCount(int value) async {
    await _preferences!.setInt(_tapCountKey, value);
  }
}
