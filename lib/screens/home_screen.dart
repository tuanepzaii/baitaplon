import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/add_monney/add_money_screen.dart';
import 'package:my_app/models/daily_limit.dart' hide DailyLimit;
import 'package:my_app/models/daily_limit_banner.dart';
import 'package:my_app/models/daily_summary_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_app/chatbox/chat_ai_screen.dart';
import 'add_expense_screen.dart';
import 'report_screen.dart';
import 'category_screen.dart';
import 'edit_expense_screen.dart';
import 'settings_screen.dart';
import 'about_screen.dart';
import 'login_screen.dart';
import '../models/expense.dart';
import '../services/daily_limit_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Expense> _expenses = [];
  double _balance = 0;
  double _monthlyLimit = 10000000;
  String _username = '';
  bool _isDarkMode = false;
  
  // Daily limit variables
  DailyLimit? _todayLimit;
  String? _lastTransactionDescription;
  
  // Formatting
  final formatCurrency = NumberFormat('#,###', 'vi_VN');
  
  // Budget by category
  final Map<String, double> _budget = {
    "Ăn uống": 2000000,
    "Đi lại": 1000000,
    "Giải trí": 1500000,
    "Mua sắm": 2500000,
    "Khác": 5000000,
  };

  @override
  void initState() {
    super.initState();
    _initializeApp();
    _checkDailySummary(); // Kiểm tra báo cáo sáng
    _loadTodayLimit(); // Load hạn mức hôm nay
  }

  Future<void> _initializeApp() async {
    await _loadTheme();
    await _loadUserData();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('theme_dark') ?? false;
    if (mounted) {
      setState(() => _isDarkMode = isDark);
    }
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('currentUser');
    
    // Check if user is logged in
    if (user == null) {
      _navigateToLogin();
      return;
    }

    // Load user-specific data
    setState(() => _username = user);
    await _loadBalance(user);
    await _loadExpenses(user);
  }

  Future<void> _loadBalance(String user) async {
    final prefs = await SharedPreferences.getInstance();
    final keyBalance = 'balance_$user';
    final balance = prefs.getDouble(keyBalance) ?? 0.0;
    if (mounted) {
      setState(() => _balance = balance);
    }
  }

  Future<void> _loadExpenses(String user) async {
    final prefs = await SharedPreferences.getInstance();
    final keyExpenses = 'expenses_$user';
    final jsonList = prefs.getStringList(keyExpenses) ?? [];
    
    final expenses = jsonList.map((e) => Expense.fromJson(e)).toList();
    if (mounted) {
      setState(() => _expenses
        ..clear()
        ..addAll(expenses));
    }
  }

  void _navigateToLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushReplacementNamed(context, '/login');
    });
  }

  Future<void> _saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final keyBalance = 'balance_$_username';
    final keyExpenses = 'expenses_$_username';

    await prefs.setDouble(keyBalance, _balance);
    final jsonList = _expenses.map((e) => e.toJson()).toList();
    await prefs.setStringList(keyExpenses, jsonList);
  }

  // Daily limit functions
  Future<void> _loadTodayLimit() async {
    final service = DailyLimitService();
    final limit = await service.getTodayLimit();
    if (mounted) {
      setState(() {
        _todayLimit = limit;
        if (limit?.transactions.isNotEmpty ?? false) {
          final last = limit!.transactions.last;
          _lastTransactionDescription = "${last.description} - ${_formatCurrency(last.amount)} đ";
        }
      });
    }
  }

  String _formatCurrency(double amount) {
    return formatCurrency.format(amount);
  }

  Future<void> _checkDailySummary() async {
    final service = DailyLimitService();
    final shouldShow = await service.shouldShowSummary();
    
    if (shouldShow && mounted) {
      final yesterdayLimit = await service.getYesterdayLimit();
      if (yesterdayLimit != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showDailySummary(yesterdayLimit);
        });
      }
    }
  }

  void _showDailySummary(DailyLimit yesterdayLimit) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DailySummaryDialog(
        date: yesterdayLimit.date,
        limitAmount: yesterdayLimit.limitAmount,
        spentAmount: yesterdayLimit.spentAmount,
        categorySpending: yesterdayLimit.categorySpending,
        transactions: yesterdayLimit.transactions
            .map((t) => t.toJson())
            .toList(),
        onSetNewLimit: (newLimit) {
          final service = DailyLimitService();
          service.setDailyLimit(newLimit);
          _loadTodayLimit();
        },
      ),
    ).then((_) {
      DailyLimitService().markSummaryShown();
    });
  }

  void _addNewExpense(Map<String, dynamic> data) {
    final category = data["category"] as String? ?? "Khác";
    final amount = data["amount"] as double;
    final title = data["title"] as String;

    final newExpense = Expense(
      title: title,
      amount: amount,
      date: DateTime.now(),
      category: category,
    );

    // Check budget limit for category
    _checkCategoryBudget(category, amount);
    
    // Update state
    setState(() {
      _expenses.add(newExpense);
      _balance -= amount;
    });

    // Save data
    _saveUserData();

    // Check monthly limit
    _checkMonthlyLimit();

    // Thêm vào daily limit
    if (_todayLimit != null) {
      final service = DailyLimitService();
      service.addTransaction(
        description: title,
        amount: amount,
        category: category,
      );
      _loadTodayLimit(); // Reload để cập nhật UI
    }
  }

  void _checkCategoryBudget(String category, double newAmount) {
    final now = DateTime.now();
    final totalByCategoryThisMonth = _expenses
        .where((e) =>
            e.category == category &&
            e.date.year == now.year &&
            e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
    
    final totalAfterAdd = totalByCategoryThisMonth + newAmount;
    final categoryLimit = _budget[category] ?? double.infinity;

    if (totalAfterAdd > categoryLimit) {
      final exceeded = totalAfterAdd - categoryLimit;
      _showWarningSnackBar(
        "⚠️ Vượt ngân sách \"$category\" (${formatCurrency.format(categoryLimit)} đ). "
        "Vượt thêm ${formatCurrency.format(exceeded)} đ.",
      );
    }
  }

  void _checkMonthlyLimit() {
    final now = DateTime.now();
    final currentMonthExpenses = _expenses.where((e) =>
        e.date.year == now.year && e.date.month == now.month);
    
    final totalThisMonth =
        currentMonthExpenses.fold(0.0, (sum, e) => sum + e.amount);

    if (totalThisMonth > _monthlyLimit) {
      final exceeded = totalThisMonth - _monthlyLimit;
      _showWarningSnackBar(
        "⚠️ Bạn đã vượt hạn mức tháng (${formatCurrency.format(_monthlyLimit)} đ). "
        "Vượt thêm ${formatCurrency.format(exceeded)} đ!",
      );
    }
  }

  void _showWarningSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.redAccent,
        content: Text(message, style: const TextStyle(color: Colors.white)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text(message, style: const TextStyle(color: Colors.white)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openAddExpense() async {
  // Tính toán chi tiêu hiện tại theo danh mục
  final Map<String, double> currentMonthSpending = {};
  final now = DateTime.now();
  
  for (var expense in _expenses) {
    if (expense.date.year == now.year && expense.date.month == now.month) {
      currentMonthSpending.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
  }

  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AddExpenseScreen(
        categoryBudgets: _budget,
        currentMonthSpending: currentMonthSpending,
      ),
    ),
  );
  
  if (result != null && result is Map<String, dynamic>) {
    _addNewExpense(result);
  }
}

  // ============ PHẦN THÊM TIỀN MỚI ============
  void _openAddMoneyScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddMoneyScreen(
          currentBalance: _balance,
          onMoneyAdded: (amount) {
            // Cập nhật số dư
            setState(() => _balance += amount);
            // Lưu vào SharedPreferences
            _saveUserData();
            // Hiển thị thông báo thành công
            _showSuccessSnackBar("✅ Đã thêm ${formatCurrency.format(amount)} đ");
          },
        ),
      ),
    );
    
    // Nếu có kết quả trả về (tuỳ chọn)
    if (result != null) {
      // Xử lý kết quả nếu cần
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('currentUser');
    
    Navigator.pushReplacementNamed(context, '/login');
  }

  Widget _buildDrawerHeader() {
    return DrawerHeader(
      decoration: BoxDecoration(
        color: _isDarkMode ? Colors.grey[900] : Colors.deepOrangeAccent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Menu chức năng",
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // User avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white24,
                child: Text(
                  _username.isNotEmpty ? _username[0].toUpperCase() : 'U',
                  style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 16),
              // User info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "💰 ${formatCurrency.format(_balance)} đ",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // Close drawer first
        onTap();
      },
    );
  }

  // ============ THAY THẾ _buildBalanceCard ============
  Widget _buildBalanceCard() {
    return GestureDetector(
      onTap: _openAddMoneyScreen,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade600,
              Colors.blue.shade600,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "💰 Số dư khả dụng",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.add_circle_outline,
                  color: Colors.white.withOpacity(0.8),
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              "${formatCurrency.format(_balance)} đ",
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            if (_balance < 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      "Số dư âm! Nhấn để nạp thêm",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
            else
              Row(
                children: [
                  Icon(
                    Icons.touch_app,
                    color: Colors.white.withOpacity(0.8),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Nhấn để nạp thêm tiền",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    final colors = {
      "Ăn uống": Colors.orange,
      "Đi lại": Colors.blue,
      "Giải trí": Colors.purple,
      "Mua sắm": Colors.green,
      "Khác": Colors.grey,
    };
    return colors[category] ?? Colors.grey;
  }

  IconData _getCategoryIcon(String category) {
    final icons = {
      "Ăn uống": Icons.restaurant,
      "Đi lại": Icons.directions_bus,
      "Giải trí": Icons.movie,
      "Mua sắm": Icons.shopping_bag,
      "Khác": Icons.more_horiz,
    };
    return icons[category] ?? Icons.more_horiz;
  }

  Widget _buildExpenseList() {
    if (_expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.money_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              "Chưa có khoản chi nào",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Nhấn nút + để thêm chi tiêu đầu tiên",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _expenses.length,
      itemBuilder: (context, index) {
        final expense = _expenses[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getCategoryColor(expense.category),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getCategoryIcon(expense.category),
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              expense.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              "${expense.category} • ${_formatDate(expense.date)}",
              style: TextStyle(color: Colors.grey[600]),
            ),
            trailing: Text(
              "-${formatCurrency.format(expense.amount)} đ",
              style: TextStyle(
                color: Colors.red[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý chi tiêu"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadUserData();
              _loadTodayLimit();
            },
            tooltip: "Làm mới",
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildDrawerHeader(),
            // ============ SỬA MENU THÊM TIỀN ============
          
            _buildMenuItem(
              icon: Icons.home,
              title: "Trang chủ",
              onTap: () {}, // Already on home
            ),
            _buildMenuItem(
              icon: Icons.bar_chart,
              title: "Báo cáo chi tiêu",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReportScreen(
                    expenses: List.from(_expenses),
                    balance: _balance,
                  ),
                ),
              ),
            ),
            _buildMenuItem(
              icon: Icons.category,
              title: "Danh mục chi tiêu",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CategoryScreen(returnMode: false),
                ),
              ),
            ),
            _buildMenuItem(
              icon: Icons.edit,
              title: "Sửa / Xóa chi tiêu",
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditExpenseScreen(
                      expenses: _expenses,
                      budget: _budget,
                    ),
                  ),
                );
                if (result == true) await _loadUserData();
              },
            ),
            _buildMenuItem(
              icon: Icons.settings,
              title: "Cài đặt",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
            _buildMenuItem(
              icon: Icons.info_outline,
              title: "Giới thiệu ứng dụng",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
            ),
            const Divider(),
            _buildMenuItem(
              icon: Icons.logout,
              title: "Đăng xuất",
              onTap: _logout,
              iconColor: Colors.redAccent,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Daily Limit Banner (nếu có)
          if (_todayLimit != null)
            DailyLimitBanner(
              limitAmount: _todayLimit!.limitAmount,
              spentAmount: _todayLimit!.spentAmount,
              lastTransaction: _lastTransactionDescription,
              onTap: () {
                // Hiển thị chi tiết daily limit
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Chi tiết hạn mức hôm nay"),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("Hạn mức: ${_formatCurrency(_todayLimit!.limitAmount)} đ"),
                        Text("Đã chi: ${_formatCurrency(_todayLimit!.spentAmount)} đ"),
                        Text("Còn lại: ${_formatCurrency(_todayLimit!.limitAmount - _todayLimit!.spentAmount)} đ"),
                        const SizedBox(height: 16),
                        if (_todayLimit!.transactions.isNotEmpty) ...[
                          const Text("Giao dịch gần nhất:", style: TextStyle(fontWeight: FontWeight.bold)),
                          ..._todayLimit!.transactions.reversed.take(3).map((t) => 
                            ListTile(
                              dense: true,
                              leading: const Icon(Icons.arrow_forward_ios, size: 16),
                              title: Text(t.description),
                              trailing: Text("-${_formatCurrency(t.amount)} đ"),
                            )
                          ),
                        ],
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Đóng"),
                      ),
                    ],
                  ),
                );
              },
              onAddExpense: _openAddExpense,
            ),
          
          _buildBalanceCard(),
          Expanded(child: _buildExpenseList()),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'ai_chat',
            mini: true,
            backgroundColor: Colors.blueAccent,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ChatAiScreen()),
            ),
            child: const Icon(Icons.smart_toy, size: 20),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'add_expense',
            onPressed: _openAddExpense,
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}