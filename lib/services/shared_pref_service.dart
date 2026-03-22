import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class SharedPrefService {
  // Singleton
  static final SharedPrefService _instance = SharedPrefService._internal();
  factory SharedPrefService() => _instance;
  SharedPrefService._internal();

  // Notifier để các màn khác lắng nghe khi monthlyIncome thay đổi
  final ValueNotifier<double> monthlyIncomeNotifier = ValueNotifier<double>(0);

  // --- Các method cũ giữ nguyên ---
  Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    monthlyIncomeNotifier.value = 0;
  }

  // --- Mới: quản lý monthlyIncome cùng notifier ---
  Future<void> loadMonthlyIncome() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getDouble('monthlyIncome') ?? 0;
    monthlyIncomeNotifier.value = value;
  }

  Future<void> setMonthlyIncome(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('monthlyIncome', value);
    monthlyIncomeNotifier.value = value; // phát tín hiệu ngay lập tức
  }

  Future<double> getMonthlyIncome() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('monthlyIncome') ?? 0;
  }
}
