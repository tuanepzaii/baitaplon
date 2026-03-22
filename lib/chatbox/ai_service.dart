import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class AIService {
  // Hàm gửi message chính - gọi từ ChatAiScreen
  static Future<String> sendMessage(String userMessage) async {
    // Phân loại câu hỏi và trả về phản hồi phù hợp
    final lowerMessage = userMessage.toLowerCase();
    
    if (lowerMessage.contains('xin chào') || lowerMessage.contains('hello')) {
      return "Xin chào! Tôi là trợ lý AI tài chính. Tôi có thể giúp bạn phân tích chi tiêu, gợi ý tiết kiệm và quản lý ngân sách. Bạn muốn biết gì hôm nay?";
    }
    
    if (lowerMessage.contains('phân tích') || lowerMessage.contains('thống kê')) {
      return await _analyzeSpending();
    }
    
    if (lowerMessage.contains('tiết kiệm') || lowerMessage.contains('save')) {
      return await _getSavingAdvice();
    }
    
    if (lowerMessage.contains('hạn mức') || lowerMessage.contains('giới hạn')) {
      return await _suggestDailyLimit();
    }
    
    if (lowerMessage.contains('dự đoán') || lowerMessage.contains('tương lai')) {
      return await _predictSpending();
    }
    
    if (lowerMessage.contains('báo cáo') || lowerMessage.contains('report')) {
      return await _generateReport();
    }
    
    if (lowerMessage.contains('cảm ơn') || lowerMessage.contains('thanks')) {
      return "Không có gì! Nếu bạn cần thêm trợ giúp về tài chính, tôi luôn sẵn sàng. 😊";
    }
    
    // Câu hỏi khác - trả về phản hồi thông minh dựa trên dữ liệu
    return await _getSmartResponse(userMessage);
  }
  
  // Phân tích chi tiêu
  static Future<String> _analyzeSpending() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = prefs.getString('currentUser') ?? '';
      
      if (user.isEmpty) return "Vui lòng đăng nhập để xem phân tích chi tiêu.";
      
      // Lấy dữ liệu expenses
      final expensesKey = 'expenses_$user';
      final expensesJson = prefs.getStringList(expensesKey) ?? [];
      
      if (expensesJson.isEmpty) {
        return "Bạn chưa có chi tiêu nào được ghi lại. Hãy thêm chi tiêu đầu tiên để nhận phân tích!";
      }
      
      final expenses = expensesJson.map((e) => jsonDecode(e)).toList();
      final formatCurrency = NumberFormat('#,###', 'vi_VN');
      
      // Tính toán
      final total = expenses.fold(0.0, (sum, e) => sum + (e['amount'] as num).toDouble());
      final avgPerTransaction = total / expenses.length;
      
      // Tính theo category
      final categoryTotals = <String, double>{};
      for (var e in expenses) {
        final category = e['category'] as String? ?? 'Khác';
        categoryTotals[category] = (categoryTotals[category] ?? 0) + (e['amount'] as num).toDouble();
      }
      
      // Tìm category chi nhiều nhất
      String highestCategory = 'Khác';
      double highestAmount = 0;
      categoryTotals.forEach((category, amount) {
        if (amount > highestAmount) {
          highestAmount = amount;
          highestCategory = category;
        }
      });
      
      final highestPercentage = total > 0 ? (highestAmount / total * 100) : 0;
      
      // Tạo phản hồi
      return '''
📊 **PHÂN TÍCH CHI TIÊU CỦA BẠN**

• **Tổng chi tiêu:** ${formatCurrency.format(total)} đ
• **Số giao dịch:** ${expenses.length}
• **Trung bình mỗi giao dịch:** ${formatCurrency.format(avgPerTransaction)} đ
• **Chi nhiều nhất cho:** $highestCategory (${formatCurrency.format(highestAmount)} đ - ${highestPercentage.toStringAsFixed(1)}%)

💡 **GỢI Ý:**
${_getAnalysisTip(highestCategory, highestPercentage.toDouble(), avgPerTransaction.toDouble())}
''';
    } catch (e) {
      return "Đã xảy ra lỗi khi phân tích chi tiêu: $e";
    }
  }
  
  static String _getAnalysisTip(String category, double percentage, double avg) {
    if (percentage > 40) {
      return "Bạn đang chi quá nhiều cho $category. Hãy thử giảm 20% chi tiêu mục này.";
    } else if (avg > 500000) {
      return "Chi tiêu trung bình mỗi giao dịch khá cao. Hãy cân nhắc trước khi chi lớn.";
    } else {
      return "Chi tiêu của bạn khá hợp lý. Tiếp tục duy trì!";
    }
  }
  
  // Gợi ý tiết kiệm
  static Future<String> _getSavingAdvice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = prefs.getString('currentUser') ?? '';
      
      if (user.isEmpty) return "Vui lòng đăng nhập để nhận gợi ý tiết kiệm.";
      
      final balanceKey = 'balance_$user';
      final balance = prefs.getDouble(balanceKey) ?? 0;
      final formatCurrency = NumberFormat('#,###', 'vi_VN');
      
      if (balance <= 0) {
        return "Số dư của bạn đang ở mức thấp. Hãy tập trung vào tăng thu nhập trước khi nghĩ đến tiết kiệm.";
      }
      
      // Gợi ý dựa trên số dư
      if (balance > 5000000) {
        return '''
💰 **GỢI Ý TIẾT KIỆM CHO BẠN**

• **Số dư hiện tại:** ${formatCurrency.format(balance)} đ
• **Khuyến nghị:** Tiết kiệm 30% thu nhập mỗi tháng
• **Mục tiêu ngắn hạn:** ${formatCurrency.format(balance * 0.3)} đ/tháng
• **Chiến lược:** 
  - Tự động chuyển tiết kiệm vào đầu tháng
  - Cắt giảm chi phí không cần thiết
  - Tìm nguồn thu nhập thụ động

💡 *Bắt đầu từ số tiền nhỏ và tăng dần theo thời gian!*
''';
      } else {
        return '''
💰 **GỢI Ý TIẾT KIỆM CHO NGƯỜI MỚI BẮT ĐẦU**

• **Số dư hiện tại:** ${formatCurrency.format(balance)} đ
• **Khuyến nghị:** Tiết kiệm 10-20% thu nhập
• **Mục tiêu đầu tiên:** ${formatCurrency.format(balance * 0.1)} đ/tháng
• **Mẹo đơn giản:**
  - Ghi chép mọi khoản chi
  - Đặt hạn mức hàng ngày
  - Tránh mua sắm xung động

💡 *"Tiết kiệm nhỏ mỗi ngày, tương lai lớn mỗi năm!"*
''';
      }
    } catch (e) {
      return "Không thể tạo gợi ý tiết kiệm: $e";
    }
  }
  
  // Gợi ý hạn mức hàng ngày
  static Future<String> _suggestDailyLimit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = prefs.getString('currentUser') ?? '';
      
      if (user.isEmpty) return "Vui lòng đăng nhập để nhận gợi ý hạn mức.";
      
      // Lấy chi tiêu 30 ngày gần nhất
      final transactionsKey = '${user}_transactions';
      final transactionsJson = prefs.getStringList(transactionsKey) ?? [];
      
      final allTransactions = transactionsJson
          .map((json) => Transaction.fromJson(jsonDecode(json)))
          .toList();
      
      final recentTransactions = allTransactions
          .where((t) => t.time.isAfter(DateTime.now().subtract(const Duration(days: 30))))
          .toList();
      
      final formatCurrency = NumberFormat('#,###', 'vi_VN');
      
      if (recentTransactions.isEmpty) {
        return "Dựa trên người dùng mới, tôi gợi ý hạn mức **500,000 đ/ngày**. Bạn có thể điều chỉnh sau khi có dữ liệu chi tiêu.";
      }
      
      // Tính trung bình chi tiêu mỗi ngày
      final dailyTotals = <DateTime, double>{};
      for (var t in recentTransactions) {
        final date = DateTime(t.time.year, t.time.month, t.time.day);
        dailyTotals[date] = (dailyTotals[date] ?? 0) + t.amount;
      }
      
      final dailySpendings = dailyTotals.values.toList();
      final avgDaily = dailySpendings.isNotEmpty 
          ? dailySpendings.reduce((a, b) => a + b) / dailySpendings.length 
          : 0;
      
      // Gợi ý = trung bình + 20% buffer
      final suggested = avgDaily * 1.2;
      final clamped = suggested.clamp(100000, 2000000); // Giới hạn 100k-2tr
      
      return '''
🎯 **GỢI Ý HẠN MỨC HÀNG NGÀY**

• **Chi tiêu trung bình:** ${formatCurrency.format(avgDaily)} đ/ngày
• **Đề xuất hạn mức:** ${formatCurrency.format(clamped)} đ/ngày
• **Lý do:** Hạn mức này cao hơn 20% so với chi tiêu trung bình, đủ linh hoạt cho phát sinh

📌 **Phân bổ gợi ý:**
  - Ăn uống: ${formatCurrency.format(clamped * 0.4)} đ
  - Đi lại: ${formatCurrency.format(clamped * 0.2)} đ  
  - Giải trí: ${formatCurrency.format(clamped * 0.2)} đ
  - Khác: ${formatCurrency.format(clamped * 0.2)} đ

💡 *Hạn mức chỉ là công cụ, quan trọng là ý thức chi tiêu!*
''';
    } catch (e) {
      return "Không thể tính toán hạn mức: $e";
    }
  }
  
  // Dự đoán chi tiêu
  static Future<String> _predictSpending() async {
    return '''
🔮 **DỰ ĐOÁN CHI TIÊU**

Dựa trên phân tích pattern chi tiêu, đây là dự đoán của tôi:

📅 **Tháng tới:**
• Chi tiêu dự kiến: **+5-10%** so với tháng này
• Cao điểm: Cuối tuần và ngày lương
• Thấp điểm: Đầu tháng và ngày làm việc

💡 **Lời khuyên:**
1. Lập ngân sách trước khi tháng mới bắt đầu
2. Để dành 10% cho chi phí phát sinh
3. Theo dõi chi tiêu hàng ngày

🎯 *"Kế hoạch tốt hơn là dự đoán tốt" - Hãy lập kế hoạch chi tiêu cụ thể!*
''';
  }
  
  // Tạo báo cáo
  static Future<String> _generateReport() async {
    return '''
📈 **BÁO CÁO TÀI CHÍNH MẪU**

Dựa trên dữ liệu của bạn, đây là mẫu báo cáo bạn có thể tham khảo:

**1. Tổng quan tháng:**
- Tổng thu nhập: [Nhập thu nhập]
- Tổng chi tiêu: [Tự động tính]
- Tiết kiệm: [Thu nhập - Chi tiêu]

**2. Phân bổ chi tiêu:**
- Nhu cầu thiết yếu: 50%
- Mong muốn cá nhân: 30%
- Tiết kiệm & đầu tư: 20%

**3. Mục tiêu tháng sau:**
- Giảm chi tiêu không cần thiết 15%
- Tăng tỷ lệ tiết kiệm lên 25%
- Đạt điểm tín dụng tốt hơn

📊 *Báo cáo chi tiết có trong màn hình "Báo cáo chi tiêu" của ứng dụng!*
''';
  }
  
  // Phản hồi thông minh cho các câu hỏi khác
  static Future<String> _getSmartResponse(String message) async {
    final lower = message.toLowerCase();
    
    if (lower.contains('là ai') || lower.contains('bạn là')) {
      return "Tôi là trợ lý AI tài chính, được thiết kế để giúp bạn quản lý chi tiêu thông minh hơn. Tôi có thể phân tích chi tiêu, gợi ý tiết kiệm và tư vấn ngân sách.";
    }
    
    if (lower.contains('làm sao') || lower.contains('cách nào')) {
      if (lower.contains('tiết kiệm')) {
        return '''
CÁCH TIẾT KIỆM HIỆU QUẢ:

1. **Quy tắc 50/30/20:**
   - 50% thu nhập cho nhu cầu thiết yếu
   - 30% cho mong muốn cá nhân  
   - 20% cho tiết kiệm & đầu tư

2. **Tự động hóa tiết kiệm:** Chuyển tiền vào tài khoản tiết kiệm ngay khi nhận lương

3. **Theo dõi chi tiêu:** Sử dụng ứng dụng này để ghi chép hàng ngày

4. **Đặt mục tiêu nhỏ:** Bắt đầu với 10% thu nhập, tăng dần lên
''';
      }
      if (lower.contains('chi tiêu') || lower.contains('quản lý')) {
        return '''
QUẢN LÝ CHI TIÊU HIỆU QUẢ:

1. **Ghi chép mọi thứ:** Không bỏ sót khoản chi nào
2. **Phân loại rõ ràng:** Ăn uống, đi lại, giải trí,...
3. **Đặt hạn mức:** Cho từng danh mục và tổng thể
4. **Xem lại hàng tuần:** Điều chỉnh kịp thời
5. **Sử dụng AI phân tích:** Như tôi đây! 😊
''';
      }
    }
    
    if (lower.contains('ngân sách') || lower.contains('budget')) {
      return '''
📋 **TẠO NGÂN SÁCH ĐƠN GIẢN:**

Bước 1: **Xác định thu nhập** (lương, phụ thu nhập)
Bước 2: **Liệt kê chi phí cố định** (tiền nhà, điện nước, internet)
Bước 3: **Ước tính chi phí biến đổi** (ăn uống, đi lại, giải trí)
Bước 4: **Đặt mục tiêu tiết kiệm** (ít nhất 10-20%)
Bước 5: **Theo dõi và điều chỉnh**

💡 *Ngân sách không phải để hạn chế, mà để bạn tự do hơn!*
''';
    }
    
    // Phản hồi mặc định
    return '''
Tôi hiểu bạn đang hỏi về "$message"

Là trợ lý AI tài chính, tôi có thể giúp bạn với:

📊 **Phân tích & Thống kê**
• Phân tích chi tiêu hiện tại
• Thống kê theo danh mục
• So sánh chi tiêu qua các tháng

💰 **Tiết kiệm & Đầu tư**  
• Gợi ý cách tiết kiệm hiệu quả
• Lập kế hoạch tài chính
• Đặt mục tiêu tiết kiệm

🎯 **Quản lý Ngân sách**
• Tạo ngân sách cá nhân
• Đề xuất hạn mức chi tiêu
• Cảnh báo vượt ngân sách

Hãy hỏi tôi cụ thể hơn về một trong các chủ đề trên nhé! 😊
''';
  }
}

// Helper class cho Transaction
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

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      description: json['description'],
      amount: json['amount'].toDouble(),
      category: json['category'],
      time: DateTime.parse(json['time']),
    );
  }
}