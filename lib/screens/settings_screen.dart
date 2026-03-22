import 'package:flutter/material.dart';
import 'package:my_app/screens/PROFILE%20SCREEN.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_app/screens/about_screen.dart';
import 'package:my_app/screens/login_screen.dart';
 // 🔥 THÊM IMPORT NÀY

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _biometricEnabled = false;
  bool _autoBackup = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // ================== LOAD SETTINGS ===================
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('darkMode') ?? false;
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      _biometricEnabled = prefs.getBool('biometric') ?? false;
      _autoBackup = prefs.getBool('autoBackup') ?? false;
    });
  }

  // ================== SAVE SETTINGS ===================
  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  // ================== LOGOUT ===================
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
    await prefs.remove('isLoggedIn');
    
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ================== UI COMPONENTS ===================
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _darkMode
              ? [Colors.blueGrey.shade900, Colors.grey.shade800]
              : [Colors.blueAccent, Colors.lightBlueAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white24,
            child: Icon(
              Icons.person,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Người dùng",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Quản lý chi tiêu cá nhân",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "Premium User",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _darkMode ? Colors.blueGrey.shade800 : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: _darkMode ? Colors.blue.shade300 : Colors.blue.shade700,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: _darkMode ? Colors.white : Colors.grey.shade800,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: _darkMode ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          trailing: trailing,
          onTap: onTap,
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 0.5,
            indent: 72,
            color: _darkMode ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: _darkMode ? Colors.white : Colors.grey.shade700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildThemeSwitch() {
    return Switch.adaptive(
      value: _darkMode,
      activeColor: Colors.blueAccent,
      onChanged: (value) {
        setState(() => _darkMode = value);
        _saveSetting('darkMode', value);
      },
    );
  }

  Widget _buildNotificationSwitch() {
    return Switch.adaptive(
      value: _notificationsEnabled,
      activeColor: Colors.green,
      onChanged: (value) {
        setState(() => _notificationsEnabled = value);
        _saveSetting('notifications', value);
      },
    );
  }

  Widget _buildBiometricSwitch() {
    return Switch.adaptive(
      value: _biometricEnabled,
      activeColor: Colors.purple,
      onChanged: (value) {
        setState(() => _biometricEnabled = value);
        _saveSetting('biometric', value);
      },
    );
  }

  Widget _buildAutoBackupSwitch() {
    return Switch.adaptive(
      value: _autoBackup,
      activeColor: Colors.orange,
      onChanged: (value) {
        setState(() => _autoBackup = value);
        _saveSetting('autoBackup', value);
      },
    );
  }

  // ================== MAIN BUILD ===================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkMode ? Colors.grey.shade900 : Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          "Cài đặt",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: _darkMode ? Colors.white : Colors.blue.shade700,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(),
            
            // GENERAL SETTINGS
            _buildSectionTitle("Cài đặt chung"),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _darkMode ? Colors.grey.shade800 : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _darkMode
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Column(
                children: [
                  _buildSettingItem(
                    icon: Icons.brightness_6,
                    title: "Chế độ tối",
                    subtitle: "Bật/tắt giao diện tối",
                    trailing: _buildThemeSwitch(),
                  ),
                  _buildSettingItem(
                    icon: Icons.notifications,
                    title: "Thông báo",
                    subtitle: "Nhận cảnh báo chi tiêu",
                    trailing: _buildNotificationSwitch(),
                  ),
                  _buildSettingItem(
                    icon: Icons.fingerprint,
                    title: "Bảo mật vân tay",
                    subtitle: "Mở khóa bằng vân tay/face ID",
                    trailing: _buildBiometricSwitch(),
                  ),
                  _buildSettingItem(
                    icon: Icons.cloud_upload,
                    title: "Tự động sao lưu",
                    subtitle: "Sao lưu dữ liệu tự động",
                    trailing: _buildAutoBackupSwitch(),
                    showDivider: false,
                  ),
                ],
              ),
            ),

            // APPLICATION SETTINGS
            _buildSectionTitle("Ứng dụng"),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _darkMode ? Colors.grey.shade800 : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _darkMode
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Column(
                children: [
                  _buildSettingItem(
                    icon: Icons.language,
                    title: "Ngôn ngữ",
                    subtitle: "Tiếng Việt",
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: _darkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    onTap: () {
                      // Chức năng ngôn ngữ
                    },
                  ),
                  _buildSettingItem(
                    icon: Icons.currency_exchange,
                    title: "Đơn vị tiền tệ",
                    subtitle: "VND (₫)",
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: _darkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    onTap: () {
                      // Chức năng tiền tệ
                    },
                  ),
                  _buildSettingItem(
                    icon: Icons.info,
                    title: "Giới thiệu ứng dụng",
                    subtitle: "Phiên bản 1.0.0",
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: _darkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutScreen()),
                      );
                    },
                    showDivider: false,
                  ),
                ],
              ),
            ),

            // ACCOUNT SETTINGS
            _buildSectionTitle("Tài khoản"),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _darkMode ? Colors.grey.shade800 : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _darkMode
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Column(
                children: [
                  // 🔥 THÊM MỤC HỒ SƠ CÁ NHÂN Ở ĐÂY
                  _buildSettingItem(
                    icon: Icons.person,
                    title: "Hồ sơ cá nhân",
                    subtitle: "Chỉnh sửa thông tin & ảnh đại diện",
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: _darkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      );
                    },
                  ),
                  Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: 72,
                    color: _darkMode ? Colors.grey.shade800 : Colors.grey.shade200,
                  ),
                  
                  _buildSettingItem(
                    icon: Icons.privacy_tip,
                    title: "Chính sách bảo mật",
                    subtitle: "Xem chính sách bảo mật",
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: _darkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    onTap: () {
                      // Chính sách bảo mật
                    },
                  ),
                  Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: 72,
                    color: _darkMode ? Colors.grey.shade800 : Colors.grey.shade200,
                  ),
                  
                  _buildSettingItem(
                    icon: Icons.help,
                    title: "Trung tâm trợ giúp",
                    subtitle: "Câu hỏi thường gặp",
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: _darkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    onTap: () {
                      // Trung tâm trợ giúp
                    },
                  ),
                  Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: 72,
                    color: _darkMode ? Colors.grey.shade800 : Colors.grey.shade200,
                  ),
                  
                  _buildSettingItem(
                    icon: Icons.logout,
                    title: "Đăng xuất",
                    subtitle: "Thoát khỏi tài khoản",
                    trailing: Icon(
                      Icons.exit_to_app,
                      color: Colors.red.shade400,
                    ),
                    onTap: () {
                      _showLogoutDialog();
                    },
                    showDivider: false,
                  ),
                ],
              ),
            ),

            // VERSION INFO
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  "Phiên bản 1.0.0 • © 2025 DNU Expense App",
                  style: TextStyle(
                    fontSize: 12,
                    color: _darkMode ? Colors.grey.shade500 : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================== LOGOUT DIALOG ===================
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Đăng xuất"),
        content: const Text("Bạn có chắc muốn đăng xuất khỏi ứng dụng?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            child: const Text(
              "Đăng xuất",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}