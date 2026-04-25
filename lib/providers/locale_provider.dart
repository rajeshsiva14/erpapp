import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _key = 'locale';
  bool _isTamil = false;

  bool get isTamil => _isTamil;
  String get lang => _isTamil ? 'ta' : 'en';
  Locale get locale => Locale(lang);

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    _isTamil = prefs.getBool(_key) ?? false;
    notifyListeners();
  }

  Future<void> toggle() async {
    _isTamil = !_isTamil;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, _isTamil);
    notifyListeners();
  }

  /// Returns Tamil string when Tamil mode, else English
  String t(String en, String ta) => _isTamil ? ta : en;
}
