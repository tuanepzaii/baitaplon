import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';

class EditExpenseScreen extends StatefulWidget {
  final List<Expense> expenses;
  final Map<String, double> budget;

  const EditExpenseScreen({
    super.key,
    required this.expenses,
    required this.budget,
  });

  @override
  State<EditExpenseScreen> createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  final formatCurrency = NumberFormat('#,###', 'vi_VN');

  /// Khi quay lại bằng nút back
  Future<bool> _onWillPop() async {
    Navigator.pop(context, widget.expenses);   // 👈 TRẢ DANH SÁCH ĐÃ THAY ĐỔI
    return false;
  }

  // =================== SỬA CHI TIÊU ===================
  void _editExpense(int index) {
    final expense = widget.expenses[index];

    final titleController = TextEditingController(text: expense.title);
    final amountController =
        TextEditingController(text: expense.amount.toStringAsFixed(0));
    String selectedCategory = expense.category ?? "Khác";

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Sửa chi tiêu"),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: "Tên khoản chi"),
                ),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: "Số tiền"),
                  keyboardType: TextInputType.number,
                ),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: widget.budget.keys
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v!),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              final newTitle = titleController.text.trim();
              final rawAmount =
                  amountController.text.replaceAll('.', '').replaceAll(',', '');
              final newAmount = double.tryParse(rawAmount);

              if (newTitle.isEmpty || newAmount == null || newAmount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("⚠️ Dữ liệu không hợp lệ")),
                );
                return;
              }

              setState(() {
                widget.expenses[index] = Expense(
                  title: newTitle,
                  amount: newAmount,
                  category: selectedCategory,
                  date: DateTime.now(),
                );
              });

              Navigator.pop(ctx);
              Navigator.pop(context, widget.expenses);   // 👈 TRẢ LẠI LIST ĐÃ SỬA
            },
            child: const Text("Lưu"),
          ),
        ],
      ),
    );
  }

  // =================== XÓA CHI TIÊU ===================
  void _deleteExpense(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc muốn xóa khoản chi này?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                widget.expenses.removeAt(index);
              });

              Navigator.pop(ctx);
              Navigator.pop(context, widget.expenses);   // 👈 TRẢ LẠI LIST ĐÃ XÓA
            },
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
  }

  // ================== UI ===================
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Sửa / Xóa chi tiêu"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, widget.expenses),
          ),
        ),

        body: widget.expenses.isEmpty
            ? const Center(child: Text("Chưa có khoản chi nào."))
            : ListView.builder(
                itemCount: widget.expenses.length,
                itemBuilder: (context, index) {
                  final e = widget.expenses[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(e.title),
                      subtitle: Text(
                        "${formatCurrency.format(e.amount)} đ - ${e.category} - ${e.date.toLocal().toString().split(' ')[0]}",
                      ),
                      trailing: Wrap(
                        spacing: 12,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _editExpense(index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteExpense(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
