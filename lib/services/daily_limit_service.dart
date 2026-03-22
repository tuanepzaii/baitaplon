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

class DailyLimitService {
  Future<DailyLimit?> getTodayLimit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUser = prefs.getString('currentUser') ?? '';
      
      // Lấy limit từ SharedPreferences
      final limitKey = '${currentUser}_dailyLimit';
      final limitAmount = prefs.getDouble(limitKey) ?? 500000.0; // Mặc định 500,000 đ
      
      // Lấy transactions của ngày hôm nay
      final today = DateTime.now();
      final transactionsKey = '${currentUser}_transactions';
      final transactionsJson = prefs.getStringList(transactionsKey) ?? [];
      
      final allTransactions = transactionsJson
          .map((json) => Transaction.fromJson(jsonDecode(json)))
          .toList();
      
      final todayTransactions = allTransactions
          .where((t) => 
              t.time.year == today.year &&
              t.time.month == today.month &&
              t.time.day == today.day)
          .toList();
      
      // Tính tổng theo category
      final categorySpending = <String, double>{};
      for (var t in todayTransactions) {
        categorySpending[t.category] = (categorySpending[t.category] ?? 0) + t.amount;
      }
      
      return DailyLimit(
        date: today,
        limitAmount: limitAmount,
        transactions: todayTransactions,
        categorySpending: categorySpending,
      );
    } catch (e) {
      print('Error getting today limit: $e');
      return null;
    }
  }

  Future<DailyLimit?> getYesterdayLimit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUser = prefs.getString('currentUser') ?? '';
      
      final limitKey = '${currentUser}_dailyLimit';
      final limitAmount = prefs.getDouble(limitKey) ?? 500000.0;
      
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final transactionsKey = '${currentUser}_transactions';
      final transactionsJson = prefs.getStringList(transactionsKey) ?? [];
      
      final allTransactions = transactionsJson
          .map((json) => Transaction.fromJson(jsonDecode(json)))
          .toList();
      
      final yesterdayTransactions = allTransactions
          .where((t) => 
              t.time.year == yesterday.year &&
              t.time.month == yesterday.month &&
              t.time.day == yesterday.day)
          .toList();
      
      final categorySpending = <String, double>{};
      for (var t in yesterdayTransactions) {
        categorySpending[t.category] = (categorySpending[t.category] ?? 0) + t.amount;
      }
      
      return DailyLimit(
        date: yesterday,
        limitAmount: limitAmount,
        transactions: yesterdayTransactions,
        categorySpending: categorySpending,
      );
    } catch (e) {
      print('Error getting yesterday limit: $e');
      return null;
    }
  }

  Future<bool> shouldShowSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('currentUser') ?? '';
    
    // Lấy thời gian lần cuối hiển thị summary
    final lastShownKey = '${currentUser}_lastSummaryShown';
    final lastShownString = prefs.getString(lastShownKey);
    
    if (lastShownString == null) {
      return true; // Chưa bao giờ hiển thị
    }
    
    final lastShown = DateTime.parse(lastShownString);
    final now = DateTime.now();
    
    // Kiểm tra nếu đã qua ngày mới và chưa hiển thị summary hôm nay
    return now.day > lastShown.day || 
           now.month > lastShown.month || 
           now.year > lastShown.year;
  }

  void markSummaryShown() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('currentUser') ?? '';
    
    final key = '${currentUser}_lastSummaryShown';
    await prefs.setString(key, DateTime.now().toIso8601String());
  }

  Future<void> setDailyLimit(double limit) async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('currentUser') ?? '';
    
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
}
Future<DailyHistory?> getHistoryByDate(DateTime date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUser = prefs.getString('currentUser') ?? '';
      
      // Lấy limit của ngày đó (hoặc mặc định)
      final limitKey = '${currentUser}_dailyLimit';
      final limitAmount = prefs.getDouble(limitKey) ?? 500000.0;
      
      // Lấy transactions
      final transactionsKey = '${currentUser}_transactions';
      final transactionsJson = prefs.getStringList(transactionsKey) ?? [];
      
      final allTransactions = transactionsJson
          .map((json) => Transaction.fromJson(jsonDecode(json)))
          .toList();
      
      // Lọc transactions theo ngày
      final dateTransactions = allTransactions
          .where((t) => 
              t.time.year == date.year &&
              t.time.month == date.month &&
              t.time.day == date.day)
          .toList();
      
      // Tính tổng theo category
      final categorySpending = <String, double>{};
      for (var t in dateTransactions) {
        categorySpending[t.category] = (categorySpending[t.category] ?? 0) + t.amount;
      }
      
      final totalSpent = dateTransactions.fold(0.0, (sum, t) => sum + t.amount);
      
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
  
  // Lấy tất cả ngày có dữ liệu
  Future<List<DateTime>> getAvailableDates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUser = prefs.getString('currentUser') ?? '';
      
      final transactionsKey = '${currentUser}_transactions';
      final transactionsJson = prefs.getStringList(transactionsKey) ?? [];
      
      if (transactionsJson.isEmpty) return [];
      
      final allTransactions = transactionsJson
          .map((json) => Transaction.fromJson(jsonDecode(json)))
          .toList();
      
      // Lấy danh sách ngày duy nhất có transactions
      final datesSet = <DateTime>{};
      for (var t in allTransactions) {
        final date = DateTime(t.time.year, t.time.month, t.time.day);
        datesSet.add(date);
      }
      
      // Sắp xếp từ mới nhất đến cũ nhất
      return datesSet.toList()
        ..sort((a, b) => b.compareTo(a));
    } catch (e) {
      print('Error getting available dates: $e');
      return [];
    }
  }

// Thêm class DailyHistory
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