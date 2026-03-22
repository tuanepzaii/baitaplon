import 'package:flutter/material.dart';

class CategoryScreen extends StatefulWidget {
  final bool returnMode; // true: chọn danh mục và trả về, false: chỉ xem
  final String? selectedCategory; // Danh mục đang chọn (nếu có)
  
  const CategoryScreen({
    super.key,
    required this.returnMode,
    this.selectedCategory,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  // Danh sách danh mục chi tiêu
  final List<Map<String, dynamic>> _categories = [
    {
      "name": "Ăn uống",
      "icon": Icons.restaurant,
      "color": Colors.orange,
      "description": "Ăn nhà hàng, cafe, đồ uống..."
    },
    {
      "name": "Đi lại",
      "icon": Icons.directions_bus,
      "color": Colors.blue,
      "description": "Xăng xe, taxi, vé máy bay..."
    },
    {
      "name": "Giải trí",
      "icon": Icons.movie,
      "color": Colors.purple,
      "description": "Xem phim, chơi game, du lịch..."
    },
    {
      "name": "Mua sắm",
      "icon": Icons.shopping_bag,
      "color": Colors.green,
      "description": "Quần áo, điện thoại, đồ dùng..."
    },
    {
      "name": "Học tập",
      "icon": Icons.school,
      "color": Colors.blueAccent,
      "description": "Sách vở, khóa học, dụng cụ..."
    },
    {
      "name": "Sức khỏe",
      "icon": Icons.local_hospital,
      "color": Colors.red,
      "description": "Khám bệnh, thuốc men, bảo hiểm..."
    },
    {
      "name": "Hóa đơn",
      "icon": Icons.receipt,
      "color": Colors.teal,
      "description": "Điện, nước, internet, điện thoại..."
    },
    {
      "name": "Khác",
      "icon": Icons.more_horiz,
      "color": Colors.grey,
      "description": "Các khoản chi khác"
    },
  ];

  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    // Khởi tạo danh mục đang chọn
    _selectedCategory = widget.selectedCategory;
  }

  void _selectCategory(String categoryName) {
    if (!widget.returnMode) return; // Chỉ cho phép chọn khi ở mode trả về
    
    setState(() {
      _selectedCategory = categoryName;
    });
  }

  void _confirmSelection() {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng chọn một danh mục")),
      );
      return;
    }
    
    // Trả về danh mục đã chọn
    Navigator.pop(context, _selectedCategory);
  }

  Widget _buildCategoryItem(Map<String, dynamic> category) {
    final name = category["name"] as String;
    final icon = category["icon"] as IconData;
    final color = category["color"] as Color;
    final description = category["description"] as String;
    
    final isSelected = _selectedCategory == name;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: isSelected ? 4 : 1,
      color: isSelected ? color.withOpacity(0.1) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? color : Colors.transparent,
          width: isSelected ? 2 : 0,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          name,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? color : null,
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle, color: color)
            : widget.returnMode
                ? Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400])
                : null,
        onTap: () => _selectCategory(name),
      ),
    );
  }

  Widget _buildReturnModeFooter() {
    if (!widget.returnMode) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Đã chọn:",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  _selectedCategory ?? "Chưa chọn",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _selectedCategory != null ? Colors.green[700] : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _confirmSelection,
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedCategory != null 
                  ? Colors.green 
                  : Colors.grey[300],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: const Text("Xác nhận"),
          ),
        ],
      ),
    );
  }

  Widget _buildViewModeContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            "Tất cả danh mục",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: _categories.length,
            itemBuilder: (context, index) => _buildCategoryItem(_categories[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectModeContent() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.blue[50],
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Chọn danh mục",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Nhấn vào danh mục để chọn, sau đó nhấn Xác nhận",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blueGrey,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 80), // Space for footer
            itemCount: _categories.length,
            itemBuilder: (context, index) => _buildCategoryItem(_categories[index]),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.returnMode ? "Chọn danh mục" : "Danh mục chi tiêu",
        ),
        actions: widget.returnMode
            ? [
                TextButton(
                  onPressed: () {
                    // Hủy và trả về null
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Hủy",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: widget.returnMode 
                ? _buildSelectModeContent()
                : _buildViewModeContent(),
          ),
          if (widget.returnMode) _buildReturnModeFooter(),
        ],
      ),
    );
  }
}