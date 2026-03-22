import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

class HomeController {
  List<Expense> expenses = [];
  double balance = 0;
  double limit = 10000000;
  String username = "";

  final Map<String, double> budget = {
    "Ăn uống": 2000000,
    "Đi lại": 1000000,
    "Giải trí": 1500000,
    "Mua sắm": 2500000,
    "Khác": 5000000,
  };

  final formatCurrency = NumberFormat('#,###', 'vi_VN');

  /// Load user
  Future<void> loadUserData(VoidCallback refresh, BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('currentUser');

    if (user == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    username = user;

    final keyBalance = "balance_$user";
    final keyExpenses = "expenses_$user";

    balance = prefs.getDouble(keyBalance) ?? 0.0;

    final list = prefs.getStringList(keyExpenses) ?? [];

    expenses = list.map((e) => Expense.fromJson(e)).toList();

    refresh();
  }

  /// Save user
  Future<void> saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final keyBalance = 'balance_$username';
    final keyExpenses = 'expenses_$username';

    await prefs.setDouble(keyBalance, balance);

    final jsonList = expenses.map((e) => e.toJson()).toList();
    await prefs.setStringList(keyExpenses, jsonList);
  }

  /// Add new expense
  void addNewExpense(
      Map<String, dynamic> data, BuildContext context, VoidCallback refresh) {
    final category = data["category"] ?? "Khác";

    final expense = Expense(
      title: data["title"],
      amount: data["amount"],
      date: DateTime.now(),
      category: category,
    );

    final now = DateTime.now();
    final monthlyTotal = expenses
        .where((e) =>
            e.category == category &&
            e.date.year == now.year &&
            e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);

    final afterAdd = monthlyTotal + expense.amount;
    final categoryLimit = budget[category] ?? double.infinity;

    if (afterAdd > categoryLimit) {
      final exceeded = afterAdd - categoryLimit;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(
            "⚠️ Vượt ngân sách \"$category\" (${formatCurrency.format(categoryLimit)} đ). "
            "Vượt ${formatCurrency.format(exceeded)} đ.",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    expenses.add(expense);
    balance -= expense.amount;

    saveUserData();
    refresh();

    /// Kiểm tra vượt hạn mức tháng
    final totalThisMonth = expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);

    if (totalThisMonth > limit) {
      final exceeded = totalThisMonth - limit;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(
            "⚠️ Vượt hạn mức tháng (${formatCurrency.format(limit)} đ). "
            "Vượt ${formatCurrency.format(exceeded)} đ!",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  /// Logout
  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('currentUser');
    Navigator.pushReplacementNamed(context, '/login');
  }
}
