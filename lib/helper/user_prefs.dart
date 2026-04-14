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
  static Future init() async => _preferences = await SharedPreferences.getInstance();

  static Future setStatusUser(bool statusUser) async => await _preferences!.setBool(_keyStatusUser, statusUser);
  static bool? getStatusUser() => _preferences!.getBool(_keyStatusUser);

  static Future setCredit(int credit) async => await _preferences!.setInt(_keyCredit, credit);
  static int? getCredit() => _preferences!.getInt(_keyCredit);

  static Future setCounter(int counter) async => await _preferences!.setInt(_keyCounter, counter);
  static int? getCounter() => _preferences!.getInt(_keyCounter);

  static Future setTimer(int timer) async => await _preferences!.setInt(_keyTimer, timer);
  static int? getTimer() => _preferences!.getInt(_keyTimer);

  static Future setCapture(int capture) async => await _preferences!.setInt(_keyCapture, capture);
  static int? getCapture() => _preferences!.getInt(_keyCapture);

  static Future setCameraExitCount(int exit) async => await _preferences!.setInt(_keyCameraExitCount, exit);
  static int? getCameraExitCount() => _preferences!.getInt(_keyCameraExitCount);

  static Future setStatusOnBoarding(bool statusOnBoarding) async => await _preferences!.setBool(_keyStatusOnBoarding, statusOnBoarding);
  static bool? getStatusOnBoarding() => _preferences!.getBool(_keyStatusOnBoarding) ?? false;
}