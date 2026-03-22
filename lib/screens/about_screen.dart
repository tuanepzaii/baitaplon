import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Giới thiệu ứng dụng"),
        backgroundColor: Colors.orange,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo ứng dụng
            Icon(
              Icons.account_balance_wallet_rounded,
              size: 80,
              color: Colors.orange.shade700,
            ),

            const SizedBox(height: 12),

            // Tên ứng dụng
            const Text(
              "Ứng dụng Quản Lý Chi Tiêu",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            // Version
            Text(
              "Phiên bản 1.0.0",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // Mô tả ứng dụng
            const Text(
              "Ứng dụng giúp người dùng theo dõi thu chi hằng ngày, "
              "xem báo cáo trực quan bằng biểu đồ, đặt hạn mức chi tiêu "
              "và quản lý tài chính cá nhân một cách hiệu quả. "
              "Được phát triển bằng Flutter © 2025.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.4),
            ),

            const SizedBox(height: 24),

            // Danh sách chức năng
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "🔥 Các tính năng nổi bật:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
              ),
            ),

            const SizedBox(height: 12),

            _featureItem(Icons.pie_chart, "Báo cáo chi tiêu bằng biểu đồ"),
            _featureItem(Icons.category, "Quản lý danh mục chi tiêu"),
            _featureItem(Icons.calendar_month, "Theo dõi chi tiêu theo ngày / tháng"),
            _featureItem(Icons.lock, "Dữ liệu lưu cục bộ, an toàn và bảo mật"),
            _featureItem(Icons.settings, "Đặt hạn mức chi tiêu"),

            const SizedBox(height: 30),

            Divider(height: 30, thickness: 1),

            const Text(
              "Phát triển bởi Tuấn Phạm – Flutter Developer",
              style: TextStyle(fontSize: 15),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Nút góp ý
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.feedback, color: Colors.white),
              label: const Text("Gửi góp ý", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
