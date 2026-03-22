import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DailySummaryDialog extends StatelessWidget {
  final DateTime date;
  final double limitAmount;
  final double spentAmount;
  final Map<String, double> categorySpending;
  final List<Map<String, dynamic>> transactions;
  final Function(double) onSetNewLimit;
  
  const DailySummaryDialog({
    super.key,
    required this.date,
    required this.limitAmount,
    required this.spentAmount,
    required this.categorySpending,
    required this.transactions,
    required this.onSetNewLimit,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = limitAmount - spentAmount;
    final percentage = (spentAmount / limitAmount) * 100;
    final isOverBudget = spentAmount > limitAmount;
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.insights,
                      size: 50,
                      color: Colors.blueAccent,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Báo cáo ngày ${DateFormat('dd/MM').format(date)}",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isOverBudget ? "❌ Đã vượt hạn mức" : "✅ Trong hạn mức",
                      style: TextStyle(
                        fontSize: 14,
                        color: isOverBudget ? Colors.red : Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Tổng quan
              _buildOverviewCard(isOverBudget, remaining, percentage),
              
              const SizedBox(height: 20),
              
              // Chi tiết theo danh mục
              if (categorySpending.isNotEmpty) ...[
                const Text(
                  "📊 Chi tiết theo danh mục:",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...categorySpending.entries.map((entry) {
                  final category = entry.key;
                  final amount = entry.value;
                  final percentage = (amount / spentAmount) * 100;
                  
                  return _buildCategoryItem(category, amount, percentage);
                }).toList(),
              ],
              
              const SizedBox(height: 20),
              
              // Gợi ý cho ngày hôm nay
              _buildSuggestionCard(isOverBudget, remaining, percentage),
              
              const SizedBox(height: 20),
              
              // Nút thiết lập hạn mức mới
              const Text(
                "🎯 Hạn mức hôm nay:",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildLimitSetter(context),
              
              const SizedBox(height: 20),
              
              // Nút đóng
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Bắt đầu ngày mới",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCard(bool isOverBudget, double remaining, double percentage) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOverBudget ? Colors.red.shade50 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isOverBudget ? Colors.red.shade200 : Colors.blue.shade200,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                "Hạn mức",
                "${_formatCurrency(limitAmount)} đ",
                Colors.blueGrey,
              ),
              _buildStatItem(
                "Đã chi",
                "${_formatCurrency(spentAmount)} đ",
                isOverBudget ? Colors.red : Colors.green,
              ),
              _buildStatItem(
                isOverBudget ? "Vượt" : "Tiết kiệm",
                "${_formatCurrency(isOverBudget ? -remaining : remaining)} đ",
                isOverBudget ? Colors.red : Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(
              isOverBudget ? Colors.red : Colors.blueAccent,
            ),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
          const SizedBox(height: 8),
          Text(
            "${percentage.toStringAsFixed(1)}% hạn mức",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(String category, double amount, double percentage) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              category,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            "${_formatCurrency(amount)} đ",
            style: TextStyle(
              color: amount > limitAmount * 0.3 ? Colors.orange : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "${percentage.toStringAsFixed(0)}%",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(bool isOverBudget, double remaining, double percentage) {
    String suggestion;
    IconData icon;
    Color color;
    
    if (isOverBudget) {
      suggestion = "Hôm qua bạn đã vượt hạn mức. Hôm nay hãy cố gắng chi tiêu ít hơn ${_formatCurrency(-remaining)} đ so với hôm qua.";
      icon = Icons.warning;
      color = Colors.orange;
    } else if (percentage >= 70) {
      suggestion = "Hôm qua bạn đã chi gần hết hạn mức. Hôm nay hãy phân bổ ngân sách hợp lý hơn.";
      icon = Icons.tips_and_updates;
      color = Colors.blue;
    } else {
      suggestion = "Bạn đã quản lý chi tiêu rất tốt! Hôm nay tiếp tục phát huy nhé!";
      icon = Icons.emoji_events;
      color = Colors.green;
    }
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              suggestion,
              style: TextStyle(
                color: color,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitSetter(BuildContext context) {
    double newLimit = limitAmount;
    
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          children: [
            Slider(
              value: newLimit,
              min: 50000,
              max: 500000,
              divisions: 9,
              label: "${_formatCurrency(newLimit)} đ",
              onChanged: (value) {
                setState(() => newLimit = value);
              },
              activeColor: Colors.blueAccent,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("50k", style: TextStyle(color: Colors.grey.shade600)),
                Text(
                  "${_formatCurrency(newLimit)} đ",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
                Text("500k", style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                onSetNewLimit(newLimit);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text("Áp dụng hạn mức mới"),
            ),
          ],
        );
      },
    );
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}