import 'package:flutter/material.dart';

class DailyLimitSetupDialog extends StatefulWidget {
  final Function(double) onLimitSet;
  
  const DailyLimitSetupDialog({
    super.key,
    required this.onLimitSet,
  });

  @override
  State<DailyLimitSetupDialog> createState() => _DailyLimitSetupDialogState();
}

class _DailyLimitSetupDialogState extends State<DailyLimitSetupDialog> {
  double _dailyLimit = 100000; // Mặc định 100k
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = _dailyLimit.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        "🎯 Thiết lập hạn mức hàng ngày",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.blueAccent,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Đặt hạn mức chi tiêu cho ngày hôm nay để quản lý tốt hơn",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          
          // Hiển thị số tiền lớn
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              children: [
                const Text(
                  "Hạn mức hôm nay",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "${_formatCurrency(_dailyLimit)} đ",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Thanh slider
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Điều chỉnh hạn mức:",
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              Slider(
                value: _dailyLimit,
                min: 50000,
                max: 5000000,
                divisions: 9,
                label: "${_formatCurrency(_dailyLimit)} đ",
                onChanged: (value) {
                  setState(() {
                    _dailyLimit = value;
                    _controller.text = value.toStringAsFixed(0);
                  });
                },
                activeColor: Colors.blueAccent,
                inactiveColor: Colors.blue.shade100,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("50k", style: TextStyle(color: Colors.grey.shade600)),
                  Text("5000k", style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          
          // Nhập tay
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: "Hoặc nhập số tiền",
              prefixIcon: const Icon(Icons.money),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              suffixText: "đ",
            ),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final parsed = double.tryParse(value);
              if (parsed != null && parsed >= 50000 && parsed <= 5000000) {
                setState(() => _dailyLimit = parsed);
              }
            },
          ),
          
          // Gợi ý nhanh
          const SizedBox(height: 15),
          const Text(
            "Gợi ý nhanh:",
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          Wrap(
            spacing: 8,
            children: [
              _buildQuickButton(100000, "100k"),
              _buildQuickButton(150000, "150k"),
              _buildQuickButton(200000, "200k"),
              _buildQuickButton(300000, "300k"),
              _buildQuickButton(300000, "500k"),
              _buildQuickButton(300000, "1000k"),
              _buildQuickButton(300000, "3000k"),
              _buildQuickButton(300000, "5000k"),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            // Dùng giá trị mặc định
            widget.onLimitSet(_dailyLimit);
          },
          child: const Text("Bỏ qua"),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onLimitSet(_dailyLimit);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          ),
          child: const Text("Xác nhận"),
        ),
      ],
    );
  }

  Widget _buildQuickButton(double amount, String label) {
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _dailyLimit = amount;
          _controller.text = amount.toStringAsFixed(0);
        });
      },
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide(
          color: _dailyLimit == amount ? Colors.blueAccent : Colors.grey.shade300,
          width: _dailyLimit == amount ? 2 : 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _dailyLimit == amount ? Colors.blueAccent : Colors.grey.shade700,
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}