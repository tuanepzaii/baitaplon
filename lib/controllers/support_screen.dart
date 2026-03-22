import 'package:flutter/material.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.orange, title: const Text("Hỗ trợ")),
      body: const Center(child: Text("Liên hệ hỗ trợ")),
    );
  }
}
