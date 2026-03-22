import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // User data
  String _fullName = "Nguyễn Văn A";
  String _email = "nguyenvana@email.com";
  String _phone = "0987654321";
  String _studentId = "DNU123456";
  String _faculty = "Công nghệ Thông tin";
  String _classCode = "CNTT-1605";
  
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  // Controllers for editing
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _studentIdController = TextEditingController();
  final TextEditingController _facultyController = TextEditingController();
  final TextEditingController _classController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _initializeControllers();
  }

  void _initializeControllers() {
    _nameController.text = _fullName;
    _emailController.text = _email;
    _phoneController.text = _phone;
    _studentIdController.text = _studentId;
    _facultyController.text = _faculty;
    _classController.text = _classCode;
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _fullName = prefs.getString('profile_name') ?? "Nguyễn Văn A";
      _email = prefs.getString('profile_email') ?? "nguyenvana@email.com";
      _phone = prefs.getString('profile_phone') ?? "0987654321";
      _studentId = prefs.getString('profile_studentId') ?? "DNU123456";
      _faculty = prefs.getString('profile_faculty') ?? "Công nghệ Thông tin";
      _classCode = prefs.getString('profile_class') ?? "CNTT-1605";
      
      final imagePath = prefs.getString('profile_image');
      if (imagePath != null && imagePath.isNotEmpty) {
        _profileImage = File(imagePath);
      }
    });
    _initializeControllers();
  }

  Future<void> _saveUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', _fullName);
    await prefs.setString('profile_email', _email);
    await prefs.setString('profile_phone', _phone);
    await prefs.setString('profile_studentId', _studentId);
    await prefs.setString('profile_faculty', _faculty);
    await prefs.setString('profile_class', _classCode);
    
    if (_profileImage != null) {
      await prefs.setString('profile_image', _profileImage!.path);
    }
  }

  // ================== IMAGE PICKER ===================
  Future<void> _pickImageFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      await _saveUserProfile();
      _showSuccessMessage("Đã thay đổi ảnh đại diện");
    }
  }

  Future<void> _takePhotoFromCamera() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      await _saveUserProfile();
      _showSuccessMessage("Đã chụp ảnh mới");
    }
  }

  void _removeProfileImage() {
    setState(() {
      _profileImage = null;
    });
    SharedPreferences.getInstance().then((prefs) {
      prefs.remove('profile_image');
    });
    _showSuccessMessage("Đã xóa ảnh đại diện");
  }

  // ================== EDIT DIALOGS ===================
  void _showEditDialog({
    required String title,
    required String currentValue,
    required TextEditingController controller,
    required Function(String) onSave,
    TextInputType keyboardType = TextInputType.text,
    String hintText = "Nhập thông tin",
  }) {
    controller.text = currentValue;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          keyboardType: keyboardType,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context);
                onSave(controller.text.trim());
                _saveUserProfile();
                _showSuccessMessage("Đã cập nhật thông tin");
              }
            },
            child: const Text("Lưu"),
          ),
        ],
      ),
    );
  }

  void _showEditFullName() {
    _showEditDialog(
      title: "Chỉnh sửa họ tên",
      currentValue: _fullName,
      controller: _nameController,
      onSave: (value) {
        setState(() => _fullName = value);
      },
    );
  }

  void _showEditEmail() {
    _showEditDialog(
      title: "Chỉnh sửa email",
      currentValue: _email,
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      hintText: "email@example.com",
      onSave: (value) {
        setState(() => _email = value);
      },
    );
  }

  void _showEditPhone() {
    _showEditDialog(
      title: "Chỉnh sửa số điện thoại",
      currentValue: _phone,
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      hintText: "0987654321",
      onSave: (value) {
        setState(() => _phone = value);
      },
    );
  }

  void _showEditStudentId() {
    _showEditDialog(
      title: "Chỉnh sửa mã sinh viên",
      currentValue: _studentId,
      controller: _studentIdController,
      hintText: "DNU123456",
      onSave: (value) {
        setState(() => _studentId = value);
      },
    );
  }

  void _showEditFaculty() {
    _showEditDialog(
      title: "Chỉnh sửa khoa",
      currentValue: _faculty,
      controller: _facultyController,
      hintText: "Công nghệ Thông tin",
      onSave: (value) {
        setState(() => _faculty = value);
      },
    );
  }

  void _showEditClass() {
    _showEditDialog(
      title: "Chỉnh sửa lớp",
      currentValue: _classCode,
      controller: _classController,
      hintText: "CNTT-1605",
      onSave: (value) {
        setState(() => _classCode = value);
      },
    );
  }

  // ================== UI COMPONENTS ===================
  Widget _buildProfileHeader() {
    return Stack(
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade700, Colors.lightBlue.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          top: 80,
          left: 0,
          right: 0,
          child: Column(
            children: [
              // Profile image with edit button
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : null,
                      child: _profileImage == null
                          ? Icon(
                              Icons.person,
                              size: 70,
                              color: Colors.grey.shade400,
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 5,
                    right: 5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.shade700,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, size: 20),
                        color: Colors.white,
                        onPressed: _showImagePickerOptions,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _fullName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                _studentId,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoItem(
            icon: Icons.email,
            label: "Email",
            value: _email,
            onEdit: _showEditEmail,
          ),
          const Divider(height: 24),
          _buildInfoItem(
            icon: Icons.phone,
            label: "Số điện thoại",
            value: _phone,
            onEdit: _showEditPhone,
          ),
          const Divider(height: 24),
          _buildInfoItem(
            icon: Icons.school,
            label: "Khoa",
            value: _faculty,
            onEdit: _showEditFaculty,
          ),
          const Divider(height: 24),
          _buildInfoItem(
            icon: Icons.class_,
            label: "Lớp",
            value: _classCode,
            onEdit: _showEditClass,
          ),
          const Divider(height: 24),
          _buildInfoItem(
            icon: Icons.badge,
            label: "Mã sinh viên",
            value: _studentId,
            onEdit: _showEditStudentId,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onEdit,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: Colors.blue.shade700,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.edit,
            color: Colors.blue.shade600,
            size: 20,
          ),
          onPressed: onEdit,
        ),
      ],
    );
  }

  Widget _buildEditNameButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ElevatedButton.icon(
        onPressed: _showEditFullName,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.blue.shade700,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.blue.shade300, width: 1),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
        icon: const Icon(Icons.edit, size: 18),
        label: const Text("Chỉnh sửa họ tên"),
      ),
    );
  }

  // ================== IMAGE PICKER OPTIONS ===================
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text("Chọn từ thư viện ảnh"),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.green),
              title: const Text("Chụp ảnh mới"),
              onTap: () {
                Navigator.pop(context);
                _takePhotoFromCamera();
              },
            ),
            if (_profileImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Xóa ảnh đại diện"),
                onTap: () {
                  Navigator.pop(context);
                  _removeProfileImage();
                },
              ),
            ListTile(
              leading: const Icon(Icons.close, color: Colors.grey),
              title: const Text("Hủy"),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ================== MAIN BUILD ===================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          "Hồ sơ cá nhân",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              _saveUserProfile();
              _showSuccessMessage("Đã lưu thông tin");
            },
            tooltip: "Lưu thay đổi",
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(),
            const SizedBox(height: 80), // Space for profile image
            
            // Edit Name Button
            _buildEditNameButton(),
            const SizedBox(height: 20),
            
            // Info Card
            _buildInfoCard(),
            
            // Statistics (Optional)
            _buildStatistics(),
            
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Thống kê cá nhân",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.calendar_month,
                value: "xxx",
                label: "Ngày sử dụng",
              ),
              _buildStatItem(
                icon: Icons.attach_money,
                value: "xxx",
                label: "Giao dịch",
              ),
              _buildStatItem(
                icon: Icons.trending_up,
                value: "8x%",
                label: "Tiết kiệm",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.blue.shade700),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}