class DailyLimit {
  final double limitAmount;
  final DateTime date;
  double spentAmount;
  final Map<String, double> categorySpending; // Chi tiết theo danh mục
  final List<DailyTransaction> transactions;

  DailyLimit({
    required this.limitAmount,
    required this.date,
    this.spentAmount = 0,
    Map<String, double>? categorySpending,
    List<DailyTransaction>? transactions,
  })  : categorySpending = categorySpending ?? {},
        transactions = transactions ?? [];

  Map<String, dynamic> toJson() {
    return {
      'limitAmount': limitAmount,
      'date': date.toIso8601String(),
      'spentAmount': spentAmount,
      'categorySpending': categorySpending,
      'transactions': transactions.map((t) => t.toJson()).toList(),
    };
  }

  static DailyLimit fromJson(Map<String, dynamic> json) {
    return DailyLimit(
      limitAmount: json['limitAmount'],
      date: DateTime.parse(json['date']),
      spentAmount: json['spentAmount'],
      categorySpending: Map<String, double>.from(json['categorySpending']),
      transactions: (json['transactions'] as List)
          .map((t) => DailyTransaction.fromJson(t))
          .toList(),
    );
  }

  double get remainingAmount => limitAmount - spentAmount;
  double get percentageSpent => (spentAmount / limitAmount) * 100;
  
  bool get isExceeded => spentAmount > limitAmount;
  bool get isNearLimit => percentageSpent >= 80 && percentageSpent < 100;
  bool get isCritical => percentageSpent >= 100;
}

class DailyTransaction {
  final String id;
  final String description;
  final double amount;
  final String category;
  final DateTime time;

  DailyTransaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.time,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'category': category,
      'time': time.toIso8601String(),
    };
  }

  static DailyTransaction fromJson(Map<String, dynamic> json) {
    return DailyTransaction(
      id: json['id'],
      description: json['description'],
      amount: json['amount'],
      category: json['category'],
      time: DateTime.parse(json['time']),
    );
  }
}