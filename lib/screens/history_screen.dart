import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';


class Transaction {
  final String description;
  final double amount;
  final String category;
  final DateTime time;

  Transaction({
    required this.description,
    required this.amount,
    required this.category,
    required this.time,
  });

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'amount': amount,
      'category': category,
      'time': time.toIso8601String(),
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      description: json['description'],
      amount: json['amount'].toDouble(),
      category: json['category'],
      time: DateTime.parse(json['time']),
    );
  }
}

class DailyLimit {
  final DateTime date;
  final double limitAmount;
  final List<Transaction> transactions;
  final Map<String, double> categorySpending;

  DailyLimit({
    required this.date,
    required this.limitAmount,
    required this.transactions,
    required this.categorySpending,
  });

  double get spentAmount {
    return transactions.fold(0, (sum, t) => sum + t.amount);
  }
}

// Thêm class DailyHistory mới
class DailyHistory {
  final DateTime date;
  final double limitAmount;
  final double totalSpent;
  final List<Transaction> transactions;
  final Map<String, double> categorySpending;

  DailyHistory({
    required this.date,
    required this.limitAmount,
    required this.totalSpent,
    required this.transactions,
    required this.categorySpending,
  });
  
  double get remaining => limitAmount - totalSpent;
  double get percentage => limitAmount > 0 ? totalSpent / limitAmount : 0;
}

class DailyLimitService {
  // Hàm lấy lịch sử theo ngày cụ thể
  Future<DailyHistory?> getHistoryByDate(DateTime date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUser = prefs.getString('currentUser') ?? '';
      
      if (currentUser.isEmpty) {
        return null;
      }
      
      // Lấy limit từ SharedPreferences
      final limitKey = '${currentUser}_dailyLimit';
      final limitAmount = prefs.getDouble(limitKey) ?? 500000.0; // Mặc định 500,000 đ
      
      // Lấy transactions
      final transactionsKey = '${currentUser}_transactions';
      final transactionsJson = prefs.getStringList(transactionsKey) ?? [];
      
      if (transactionsJson.isEmpty) {
        return DailyHistory(
          date: date,
          limitAmount: limitAmount,
          totalSpent: 0,
          transactions: [],
          categorySpending: {},
        );
      }
      
      // Parse tất cả transactions
      final allTransactions = <Transaction>[];
      for (var jsonString in transactionsJson) {
        try {
          final json = jsonDecode(jsonString) as Map<String, dynamic>;
          final transaction = Transaction.fromJson(json);
          allTransactions.add(transaction);
        } catch (e) {
          print('Error parsing transaction JSON: $e');
        }
      }
      
      // Lọc transactions theo ngày
      final dateTransactions = allTransactions
          .where((t) => 
              t.time.year == date.year &&
              t.time.month == date.month &&
              t.time.day == date.day)
          .toList();
      
      // Tính tổng chi tiêu
      final totalSpent = dateTransactions.fold(0.0, (sum, t) => sum + t.amount);
      
      // Tính tổng theo category
      final categorySpending = <String, double>{};
      for (var t in dateTransactions) {
        categorySpending[t.category] = (categorySpending[t.category] ?? 0) + t.amount;
      }
      
      return DailyHistory(
        date: date,
        limitAmount: limitAmount,
        totalSpent: totalSpent,
        transactions: dateTransactions,
        categorySpending: categorySpending,
      );
    } catch (e) {
      print('Error getting history by date: $e');
      return null;
    }
  }
  
  // Các hàm cũ vẫn giữ nguyên
  Future<DailyLimit?> getTodayLimit() async {
    try {
      final today = DateTime.now();
      final history = await getHistoryByDate(today);
      
      if (history == null) {
        return null;
      }
      
      return DailyLimit(
        date: history.date,
        limitAmount: history.limitAmount,
        transactions: history.transactions,
        categorySpending: history.categorySpending,
      );
    } catch (e) {
      print('Error getting today limit: $e');
      return null;
    }
  }

  Future<DailyLimit?> getYesterdayLimit() async {
    try {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final history = await getHistoryByDate(yesterday);
      
      if (history == null) {
        return null;
      }
      
      return DailyLimit(
        date: history.date,
        limitAmount: history.limitAmount,
        transactions: history.transactions,
        categorySpending: history.categorySpending,
      );
    } catch (e) {
      print('Error getting yesterday limit: $e');
      return null;
    }
  }

  Future<bool> shouldShowSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('currentUser') ?? '';
    
    if (currentUser.isEmpty) return false;
    
    final lastShownKey = '${currentUser}_lastSummaryShown';
    final lastShownString = prefs.getString(lastShownKey);
    
    if (lastShownString == null) {
      return true;
    }
    
    final lastShown = DateTime.parse(lastShownString);
    final now = DateTime.now();
    
    return now.day > lastShown.day || 
           now.month > lastShown.month || 
           now.year > lastShown.year;
  }

  void markSummaryShown() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('currentUser') ?? '';
    
    if (currentUser.isEmpty) return;
    
    final key = '${currentUser}_lastSummaryShown';
    await prefs.setString(key, DateTime.now().toIso8601String());
  }

  Future<void> setDailyLimit(double limit) async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('currentUser') ?? '';
    
    if (currentUser.isEmpty) return;
    
    final key = '${currentUser}_dailyLimit';
    await prefs.setDouble(key, limit);
  }

  Future<void> addTransaction({
    required String description,
    required double amount,
    required String category,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('currentUser') ?? '';
    
    if (currentUser.isEmpty) return;
    
    final transactionsKey = '${currentUser}_transactions';
    final transactionsJson = prefs.getStringList(transactionsKey) ?? [];
    
    final newTransaction = Transaction(
      description: description,
      amount: amount,
      category: category,
      time: DateTime.now(),
    );
    
    transactionsJson.add(jsonEncode(newTransaction.toJson()));
    await prefs.setStringList(transactionsKey, transactionsJson);
  }
  
  // Lấy tất cả ngày có dữ liệu
  Future<List<DateTime>> getAvailableDates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUser = prefs.getString('currentUser') ?? '';
      
      if (currentUser.isEmpty) return [];
      
      final transactionsKey = '${currentUser}_transactions';
      final transactionsJson = prefs.getStringList(transactionsKey) ?? [];
      
      if (transactionsJson.isEmpty) return [];
      
      final allTransactions = <Transaction>[];
      for (var jsonString in transactionsJson) {
        try {
          final json = jsonDecode(jsonString) as Map<String, dynamic>;
          final transaction = Transaction.fromJson(json);
          allTransactions.add(transaction);
        } catch (e) {
          print('Error parsing transaction JSON: $e');
        }
      }
      
      final datesSet = <DateTime>{};
      for (var t in allTransactions) {
        final date = DateTime(t.time.year, t.time.month, t.time.day);
        datesSet.add(date);
      }
      
      return datesSet.toList()
        ..sort((a, b) => b.compareTo(a));
    } catch (e) {
      print('Error getting available dates: $e');
      return [];
    }
  }
}