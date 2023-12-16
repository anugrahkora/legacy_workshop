import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppSharedPrefs {
  static AppSharedPrefs? _instance;
  SharedPreferences? _preferences;

  AppSharedPrefs._();

  static Future<AppSharedPrefs> getInstance() async {
    if (_instance == null) {
      _instance = AppSharedPrefs._();
      await _instance!._init();
    }
    return _instance!;
  }

  Future<void> _init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  // Methods for reading and writing to preferences
  String? getString(String key) {
    return _preferences?.getString(key);
  }

  Future<bool> setString(String key, String value) {
    return _preferences?.setString(key, value) ?? Future.value(false);
  }

  int getInt(String key) {
    return _preferences?.getInt(key) ?? 0;
  }

  Future<bool> setInt(String key, int value) {
    return _preferences?.setInt(key, value) ?? Future.value(false);
  }

  bool getBool(String key) {
    return _preferences?.getBool(key) ?? false;
  }

  Future<bool> setBool(String key, bool value) {
    return _preferences?.setBool(key, value) ?? Future.value(false);
  }

  double getDouble(String key) {
    return _preferences?.getDouble(key) ?? 0.0;
  }

  Future<bool> setDouble(String key, double value) {
    return _preferences?.setDouble(key, value) ?? Future.value(false);
  }

  List<String>? getStringList(String key) {
    return _preferences?.getStringList(key);
  }

  Future<bool> setStringList(String key, List<String> value) {
    return _preferences?.setStringList(key, value) ?? Future.value(false);
  }

  Map<String, dynamic> getJson(String key) {
    return json.decode(_preferences?.getString(key) ?? "{}");
  }

  Future<bool> setJson(String key, Map<String, dynamic> value) {
    return _preferences?.setString(key, json.encode(value)) ??
        Future.value(false);
  }

  bool containsKey(String key) {
    return _preferences?.containsKey(key) ?? false;
  }


  Future<bool> clear() {
    return _preferences?.clear() ?? Future.value(false);
  }
}
