import 'package:flutter/material.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.orange, title: const Text("Bảo mật ứng dụng")),
      body: const Center(child: Text("Mật khẩu / Vân tay")),
    );
  }
}
