import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/expense.dart';
import '../controllers/report_controller.dart';

class ReportScreen extends StatefulWidget {
  final List<Expense> expenses;
  final double balance;

  const ReportScreen({
    super.key,
    required this.expenses,
    required this.balance,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late ReportController controller;
  bool showCalendar = false;

  @override
  void initState() {
    super.initState();
    controller = ReportController(widget.expenses);
    controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    controller.disposeController();
    controller.dispose();
    super.dispose();
  }

  void _editLimit() {
    final txt = TextEditingController(
        text: controller.monthlyLimit.toInt().toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Đặt hạn mức chi tiêu tháng"),
        content: TextField(
          controller: txt,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "Hạn mức (đ)"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              final money = double.tryParse(txt.text);
              if (money != null && money > 0) {
                controller.updateLimit(money);
                Navigator.pop(ctx);
              }
            },
            child: const Text("Lưu"),
          )
        ],
      ),
    );
  }

  Map<String, double> _calculateCategoryTotals() {
    final totals = <String, double>{};
    for (var e in controller.expenses) {
      final key = e.category ?? e.title;
      totals[key] = (totals[key] ?? 0) + e.amount;
    }
    return totals;
  }

  @override
  Widget build(BuildContext context) {
    final todayExpenses =
        controller.getExpensesByDay(controller.selectedDay);
    final monthTotals = controller.getMonthlyTotals();

    String key = DateFormat('MM/yyyy').format(DateTime.now());
    double currentSpending = monthTotals[key] ?? 0;

    double remaining = controller.monthlyIncome - currentSpending;
    bool exceeded = currentSpending > controller.monthlyLimit;

    final categoryTotals = _calculateCategoryTotals();
    final totalAmount = categoryTotals.values.isEmpty
        ? 1
        : categoryTotals.values.reduce((a, b) => a + b);

    final colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.red,
      Colors.purple,
      Colors.teal,
      Colors.brown,
      Colors.pink,
    ];

    final sections = <PieChartSectionData>[];
    final entries = categoryTotals.entries.toList();

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final percent = entry.value / totalAmount * 100;

      sections.add(
        PieChartSectionData(
          value: entry.value,
          color: colors[i % colors.length],
          radius: 60,
          title: "${percent.toStringAsFixed(1)}%",
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Báo cáo chi tiêu"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _editLimit,
          ),

          IconButton(
            icon: Icon(
              showCalendar ? Icons.calendar_month : Icons.calendar_today,
            ),
            onPressed: () => setState(() => showCalendar = !showCalendar),
          ),
        ],
      ),

      // ⭐ TOÀN BỘ BODY CUỘN ĐƯỢC ⭐
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ===== LỊCH =====
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: showCalendar ? 350 : 0,
              child: TableCalendar(
                firstDay: DateTime(2020),
                lastDay: DateTime(2030),
                focusedDay: controller.focusedDay,
                selectedDayPredicate: (d) =>
                    isSameDay(controller.selectedDay, d),
                onDaySelected: (selected, focused) =>
                    controller.selectDay(selected, focused),
                calendarFormat: CalendarFormat.month,
                startingDayOfWeek: StartingDayOfWeek.monday,
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: Colors.blue.shade300,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// ===== SỐ DƯ =====
            Text(
              "Số dư hiện tại: ${NumberFormat('#,###', 'vi_VN').format(widget.balance)} đ",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 8),

            /// ===== HẠN MỨC =====
            Text(
              "Hạn mức chi tiêu tháng: ${NumberFormat('#,###', 'vi_VN').format(controller.monthlyLimit)} đ",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 16),

            /// ===== TỔNG CHI =====
            Text(
              "Tổng chi tiêu: ${NumberFormat('#,###', 'vi_VN').format(controller.getTotal())} đ",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            /// ===== BIỂU ĐỒ =====
            if (categoryTotals.isNotEmpty)
              Container(
                height: 280,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(blurRadius: 6, color: Colors.black12)
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      "Tỷ lệ chi tiêu theo danh mục",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: PieChart(
                        PieChartData(
                          sections: sections,
                          sectionsSpace: 3,
                          centerSpaceRadius: 40,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            /// ===== DANH SÁCH CHI HÔM NAY =====
            Text(
              "Chi tiêu ngày ${DateFormat('dd/MM/yyyy').format(controller.selectedDay)}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: todayExpenses.length,
              itemBuilder: (context, i) {
                final e = todayExpenses[i];
                return ListTile(
                  title: Text(e.title),
                  subtitle:
                      Text(DateFormat('dd/MM/yyyy').format(e.date)),
                  trailing: Text(
                    "${NumberFormat('#,###', 'vi_VN').format(e.amount)} đ",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/edit_expense',
                      arguments: e,
                    ).then((_) => setState(() {}));
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            /// ===== XEM CHI TIÊU THÁNG =====
            GestureDetector(
              onTap: () => controller.showMonthlyDetail(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: exceeded ? Colors.red : Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    "Xem chi tiêu tháng",
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
