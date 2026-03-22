import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _isLogin = true;
  String? _error;

  String get _host => Platform.isAndroid ? 'http://10.0.2.2:3000' : 'http://localhost:3000';

  Future<void> _setLoginSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('currentUser', email);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final endpoint = _isLogin ? '/api/auth/login' : '/api/auth/register?=null';
    final url = Uri.parse('$_host$endpoint');

    final body = jsonEncode({
      'email': _emailController.text.trim(),
      'password': _passwordController.text.trim(),
    });

    try {
      final res = await http.post(url, headers: {'Content-Type': 'application/json'}, body: body);

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (_isLogin) {
          await _setLoginSession(_emailController.text.trim());
          if (!mounted) return;
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          setState(() {
            _isLogin = true;
            _error = 'Ðang ký thành công. Vui lòng dang nh?p.';
          });
        }
      } else {
        final data = res.body.isNotEmpty ? jsonDecode(res.body) : null;
        setState(() {
          _error = (data is Map && data['message'] != null) ? data['message'] : 'L?i ${res.statusCode}';
        });
      }
    } catch (e) {
      setState(() => _error = 'L?i k?t n?i: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Ðang nh?p' : 'Ðang ký')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_error!, style: const TextStyle(color: Colors.red)),
                ),
              if (!_isLogin)
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Tên'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Nh?p tên' : null,
                ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => (v == null || v.isEmpty) ? 'Nh?p email' : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'M?t kh?u'),
                obscureText: true,
                validator: (v) => (v == null || v.isEmpty) ? 'Nh?p m?t kh?u' : null,
              ),
              const SizedBox(height: 20),
              _loading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: Text(_isLogin ? 'Ðang nh?p' : 'Ðang ký'),
                      ),
                    ),
              TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(
                  _isLogin ? 'Chua có tài kho?n? Ðang ký' : 'Ðã có tài kho?n? Ðang nh?p',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
