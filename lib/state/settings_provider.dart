import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.light;
  bool streamResponses = true;
  bool soundEffects = false;

  SettingsProvider() {
    _restore();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final dark = prefs.getBool('dark') ?? false;
    themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    streamResponses = prefs.getBool('stream') ?? true;
    soundEffects = prefs.getBool('sound') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark', themeMode == ThemeMode.dark);
  }

  Future<void> toggleStream() async {
    streamResponses = !streamResponses;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('stream', streamResponses);
  }

  Future<void> toggleSound() async {
    soundEffects = !soundEffects;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound', soundEffects);
  }
}
