import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddExpenseScreen extends StatefulWidget {
  final Map<String, double> categoryBudgets;
  final Map<String, double> currentMonthSpending;
  
  const AddExpenseScreen({
    super.key,
    required this.categoryBudgets,
    this.currentMonthSpending = const {},
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final NumberFormat _formatCurrency = NumberFormat('#,###', 'vi_VN');
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  
  double _selectedAmount = 0;
  String _selectedCategory = "Ăn uống";
  DateTime _selectedDate = DateTime.now();
  
  // Các mức tiền nhanh
  final List<double> _quickAmounts = [10000, 20000, 50000, 100000, 200000];
  
  // Danh mục chi tiêu
  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Ăn uống',
      'icon': Icons.restaurant,
      'color': Colors.orange,
      'budget': 2000000,
    },
    {
      'name': 'Đi lại',
      'icon': Icons.directions_car,
      'color': Colors.blue,
      'budget': 1000000,
    },
    {
      'name': 'Giải trí',
      'icon': Icons.movie,
      'color': Colors.purple,
      'budget': 1500000,
    },
    {
      'name': 'Mua sắm',
      'icon': Icons.shopping_bag,
      'color': Colors.green,
      'budget': 2500000,
    },
    {
      'name': 'Khác',
      'icon': Icons.more_horiz,
      'color': Colors.grey,
      'budget': 5000000,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Cập nhật ngân sách từ widget
    _updateCategoryBudgets();
  }

  void _updateCategoryBudgets() {
    for (var category in _categories) {
      final categoryName = category['name'];
      if (widget.categoryBudgets.containsKey(categoryName)) {
        category['budget'] = widget.categoryBudgets[categoryName];
      }
    }
  }

  double _getRemainingBudget(String category) {
    final budget = widget.categoryBudgets[category] ?? 0;
    final spent = widget.currentMonthSpending[category] ?? 0;
    return budget - spent;
  }

  double _getBudgetPercentage(String category) {
    final budget = widget.categoryBudgets[category] ?? 1;
    final spent = widget.currentMonthSpending[category] ?? 0;
    return (spent / budget) * 100;
  }

  Color _getBudgetColor(String category) {
    final percentage = _getBudgetPercentage(category);
    if (percentage >= 100) return Colors.red;
    if (percentage >= 80) return Colors.orange;
    if (percentage >= 50) return Colors.yellow.shade700;
    return Colors.green;
  }

  void _addExpense() {
    if (_titleController.text.isEmpty) {
      _showErrorSnackBar('Vui lòng nhập tiêu đề');
      return;
    }
    
    if (_selectedAmount <= 0) {
      _showErrorSnackBar('Vui lòng nhập số tiền hợp lệ');
      return;
    }

    // Kiểm tra vượt ngân sách
    final remainingBudget = _getRemainingBudget(_selectedCategory);
    if (_selectedAmount > remainingBudget) {
      _showWarningDialog(remainingBudget);
      return;
    }

    // Trả về kết quả
    final result = {
      'title': _titleController.text,
      'amount': _selectedAmount,
      'category': _selectedCategory,
      'date': _selectedDate,
      'note': _noteController.text.isNotEmpty ? _noteController.text : null,
    };

    Navigator.pop(context, result);
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showWarningDialog(double remainingBudget) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Cảnh báo vượt ngân sách'),
        content: Text(
          'Ngân sách còn lại cho "$_selectedCategory" là ${_formatCurrency.format(remainingBudget)} đ.\n'
          'Bạn muốn tiếp tục chi ${_formatCurrency.format(_selectedAmount)} đ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Đóng dialog cảnh báo
              _confirmAddExpense(); // Tiếp tục thêm
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('Vẫn thêm'),
          ),
        ],
      ),
    );
  }

  void _confirmAddExpense() {
    final result = {
      'title': _titleController.text,
      'amount': _selectedAmount,
      'category': _selectedCategory,
      'date': _selectedDate,
      'note': _noteController.text.isNotEmpty ? _noteController.text : null,
    };

    Navigator.pop(context, result);
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.red.shade600,
            Colors.orange.shade600,
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Thêm chi tiêu mới',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _selectedDate.day == DateTime.now().day
                ? 'Hôm nay - ${DateFormat('dd/MM/yyyy').format(_selectedDate)}'
                : DateFormat('dd/MM/yyyy').format(_selectedDate),
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetInfo() {
    final remainingBudget = _getRemainingBudget(_selectedCategory);
    final percentage = _getBudgetPercentage(_selectedCategory);
    final budgetColor = _getBudgetColor(_selectedCategory);
    
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: budgetColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ngân sách "$_selectedCategory"',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: budgetColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: budgetColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey.shade200,
            color: budgetColor,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 10),
          Text(
            'Còn lại: ${_formatCurrency.format(remainingBudget)} đ',
            style: TextStyle(
              fontSize: 14,
              color: remainingBudget <= 0 ? Colors.red : Colors.green.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (remainingBudget <= 0) ...[
            const SizedBox(height: 5),
            Text(
              '⚠️ Đã vượt ngân sách!',
              style: TextStyle(
                fontSize: 12,
                color: Colors.red,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTitleInput() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tiêu đề chi tiêu',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              hintText: 'VD: Ăn trưa, Mua sắm, Xăng xe...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: const Icon(Icons.edit, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Số tiền',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          // Chọn số tiền nhanh
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _quickAmounts.map((amount) {
              bool isSelected = _selectedAmount == amount;
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedAmount = amount;
                    _amountController.text = amount.toStringAsFixed(0);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.red.shade600 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.red.shade600 : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    '${_formatCurrency.format(amount)} đ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          // Nhập số tiền tùy chỉnh
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Nhập số tiền',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: const Icon(Icons.money, color: Colors.green),
              suffixText: 'VND',
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                double parsed = double.tryParse(value.replaceAll(RegExp(r'[.,\s]'), '')) ?? 0;
                setState(() {
                  _selectedAmount = parsed;
                });
              } else {
                setState(() {
                  _selectedAmount = 0;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Danh mục',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                bool isSelected = _selectedCategory == category['name'];
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category['name'];
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? category['color'] : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? category['color'] : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          category['icon'],
                          color: isSelected ? Colors.white : category['color'],
                          size: 20,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          category['name'],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteInput() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ghi chú (tùy chọn)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Thêm ghi chú về khoản chi này...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, color: Colors.blue, size: 20),
          const SizedBox(width: 10),
          const Text(
            'Ngày chi tiêu:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () async {
              final pickedDate = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              
              if (pickedDate != null) {
                setState(() {
                  _selectedDate = pickedDate;
                });
              }
            },
            child: Row(
              children: [
                Text(
                  DateFormat('dd/MM/yyyy').format(_selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(Icons.arrow_drop_down, color: Colors.blue),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      margin: const EdgeInsets.all(25),
      child: Column(
        children: [
          ElevatedButton(
            onPressed: _addExpense,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 40),
              elevation: 5,
              minimumSize: const Size(double.infinity, 60),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, size: 24),
                SizedBox(width: 10),
                Text(
                  'Thêm chi tiêu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Hủy',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
        ),
      ),
      backgroundColor: const Color(0xFFF8FAFD),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildBudgetInfo(),
            _buildTitleInput(),
            _buildAmountSection(),
            _buildCategorySection(),
            _buildNoteInput(),
            _buildDatePicker(),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }
}