import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pie_chart/pie_chart.dart';   // <-- thêm dòng này
import '../models/expense.dart';
import '../services/shared_pref_service.dart';

class ReportController extends ChangeNotifier {
  double monthlyIncome = 0;
  double monthlyLimit = 5000000;

  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();

  List<Expense> expenses;

  ReportController(this.expenses) {
    final service = SharedPrefService();
    service.loadMonthlyIncome();

    monthlyIncome = service.monthlyIncomeNotifier.value;
    service.monthlyIncomeNotifier.addListener(_onIncomeChanged);
  }

  void disposeController() {
    SharedPrefService().monthlyIncomeNotifier.removeListener(_onIncomeChanged);
  }

  void _onIncomeChanged() {
    monthlyIncome = SharedPrefService().monthlyIncomeNotifier.value;
    notifyListeners();
  }

  double getTotal() {
    return expenses.fold(0, (sum, e) => sum + e.amount);
  }

  List<Expense> getExpensesByDay(DateTime day) {
    return expenses.where((e) =>
        e.date.year == day.year &&
        e.date.month == day.month &&
        e.date.day == day.day).toList();
  }

  Map<String, double> getMonthlyTotals() {
    final Map<String, double> monthly = {};
    for (var e in expenses) {
      String key = DateFormat('MM/yyyy').format(e.date);
      monthly[key] = (monthly[key] ?? 0) + e.amount;
    }
    return monthly;
  }

  List<Expense> getThisMonthExpenses() {
    String current = DateFormat('MM/yyyy').format(DateTime.now());

    return expenses
        .where((e) => DateFormat('MM/yyyy').format(e.date) == current)
        .toList();
  }

  void selectDay(DateTime day, DateTime focus) {
    selectedDay = day;
    focusedDay = focus;
    notifyListeners();
  }

  void updateLimit(double value) {
    monthlyLimit = value;
    notifyListeners();
  }

  void showMonthlyDetail(BuildContext context) {
    final monthExp = getThisMonthExpenses();
    final total = monthExp.fold(0.0, (sum, e) => sum + e.amount);

    final exceeded = total > monthlyLimit;
    final remaining = monthlyIncome - total;

    final categoryTotals = <String, double>{};
    for (var e in monthExp) {
      categoryTotals[e.title] = (categoryTotals[e.title] ?? 0) + e.amount;
    }

    String maxCategory = "";
    double maxAmount = 0;

    categoryTotals.forEach((key, value) {
      if (value > maxAmount) {
        maxCategory = key;
        maxAmount = value;
      }
    });

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Chi tiêu tháng này",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // ⭐⭐⭐ THÊM BIỂU ĐỒ TRÒN
            if (categoryTotals.isNotEmpty)
              SizedBox(
                height: 200,
                child: PieChart(
                  dataMap: categoryTotals,
                  chartRadius: 120,
                  chartLegendSpacing: 20,
                  chartValuesOptions: const ChartValuesOptions(
                    showChartValuesInPercentage: true,
                    showChartValues: true,
                    decimalPlaces: 1,
                  ),
                  legendOptions: const LegendOptions(
                    showLegends: true,
                    legendPosition: LegendPosition.right,
                  ),
                ),
              ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: monthExp.length,
                itemBuilder: (context, i) {
                  final e = monthExp[i];
                  return ListTile(
                    title: Text(e.title),
                    subtitle: Text(DateFormat('dd/MM/yyyy').format(e.date)),
                    trailing: Text(
                      "${NumberFormat('#,###', 'vi_VN').format(e.amount)} đ",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.pushNamed(context, '/edit_expense', arguments: e)
                          .then((_) => Navigator.pop(context));
                    },
                  );
                },
              ),
            ),

            exceeded
                ? Text(
                    "Bạn đã tiêu quá mức!\nDanh mục nhiều nhất: $maxCategory (${NumberFormat('#,###', 'vi_VN').format(maxAmount)} đ)",
                    style: const TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  )
                : Text(
                    "Tiêu trong mức cho phép.\n Đã tiêu: ${NumberFormat('#,###', 'vi_VN').format(remaining)} đ",
                    style: const TextStyle(
                        color: Colors.green, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
          ],
        ),
      ),
    );
  }

  getCategoryTotals() {}
}
