// lib/core/constants.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppConstants {
  static final currencyFormat = NumberFormat('#,###', 'vi_VN');
  
  static final List<Map<String, dynamic>> categories = [
    {"name": "Ăn uống", "icon": Icons.restaurant, "color": Colors.orange},
    {"name": "Đi lại", "icon": Icons.directions_bus, "color": Colors.blue},
    {"name": "Giải trí", "icon": Icons.movie, "color": Colors.purple},
    {"name": "Mua sắm", "icon": Icons.shopping_bag, "color": Colors.green},
    {"name": "Khác", "icon": Icons.more_horiz, "color": Colors.grey},
  ];

  static Map<String, double> get defaultBudgets => {
    "Ăn uống": 2000000,
    "Đi lại": 1000000,
    "Giải trí": 1500000,
    "Mua sắm": 2500000,
    "Khác": 5000000,
  };

  static Color getCategoryColor(String categoryName) {
    final category = categories.firstWhere(
      (c) => c["name"] == categoryName,
      orElse: () => categories.last,
    );
    return category["color"] as Color;
  }

  static IconData getCategoryIcon(String categoryName) {
    final category = categories.firstWhere(
      (c) => c["name"] == categoryName,
      orElse: () => categories.last,
    );
    return category["icon"] as IconData;
  }
}