import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ai_service.dart';

class ChatMessage {
  final String role;
  final String text;

  ChatMessage({required this.role, required this.text});

  Map<String, dynamic> toJson() => {
        "role": role,
        "text": text,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      role: json["role"],
      text: json["text"],
    );
  }
}

class ChatAiScreen extends StatefulWidget {
  const ChatAiScreen({super.key});

  @override
  State<ChatAiScreen> createState() => _ChatAiScreenState();
}

class _ChatAiScreenState extends State<ChatAiScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _loading = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadChatHistory();
    // Thêm tin nhắn chào mừng nếu chưa có
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_messages.isEmpty) {
        _addWelcomeMessage();
      }
    });
  }

  void _addWelcomeMessage() {
    final welcomeMsg = ChatMessage(
      role: "ai",
      text: "🤖 **Xin chào! Tôi là trợ lý AI tài chính**\n\n"
            "Tôi có thể giúp bạn:\n"
            "• 📊 Phân tích chi tiêu hiện tại\n"
            "• 💰 Gợi ý cách tiết kiệm hiệu quả\n"
            "• 🎯 Đề xuất hạn mức hàng ngày\n"
            "• 🔮 Dự đoán chi tiêu tương lai\n"
            "• 📈 Tư vấn quản lý ngân sách\n\n"
            "Hãy hỏi tôi bất cứ điều gì về tài chính cá nhân! 😊",
    );
    
    setState(() {
      _messages.add(welcomeMsg);
    });
    _saveChatHistory();
    _scrollToBottom();
  }

  Future<void> _loadChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('chat_ai_history');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      if (!mounted) return;
      setState(() {
        _messages.clear();
        _messages.addAll(
          decoded.map((e) => ChatMessage.fromJson(e)).toList(),
        );
      });
      _scrollToBottom();
    }
  }

  Future<void> _saveChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    // Giới hạn lịch sử 50 tin nhắn gần nhất
    final messagesToSave = _messages.length > 50 
        ? _messages.sublist(_messages.length - 50) 
        : _messages;
    
    final data = jsonEncode(messagesToSave.map((e) => e.toJson()).toList());
    await prefs.setString('chat_ai_history', data);
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(role: "user", text: text));
      _loading = true;
    });

    _controller.clear();
    await _saveChatHistory();
    _scrollToBottom();

    try {
      final reply = await AIService.sendMessage(text);
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(role: "ai", text: reply));
      });
      await _saveChatHistory();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(
          role: "ai",
          text: "❌ Xin lỗi, đã xảy ra lỗi khi xử lý yêu cầu của bạn. Vui lòng thử lại sau.",
        ));
      });
    }

    if (!mounted) return;
    setState(() => _loading = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _bubble(ChatMessage msg) {
    final isUser = msg.role == "user";
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser)
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Image(image: NetworkImage("https://upload.wikimedia.org/wikipedia/commons/d/d3/Logo_DAI_NAM.png"),),
            ),
          
          Expanded(
            child: Column(
              crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(
                    left: isUser ? 40 : 8,
                    right: isUser ? 0 : 40,
                  ),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? Colors.deepOrange.withOpacity(0.9)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isUser ? Colors.transparent : Colors.grey.shade300,
                    ),
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: EdgeInsets.only(
                    left: isUser ? 0 : 48,
                    right: isUser ? 0 : 12,
                  ),
                  child: Text(
                    isUser ? "Bạn" : "AI Assistant",
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          if (isUser)
            const CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(
                Icons.person,
                color: Colors.white,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestedPrompts() {
    final prompts = [
      "Phân tích chi tiêu của tôi",
      "Gợi ý cách tiết kiệm",
      "Hạn mức hàng ngày nên đặt bao nhiêu?",
      "Dự đoán chi tiêu tháng tới",
      "Cách quản lý ngân sách hiệu quả",
      "Tôi nên đầu tư như thế nào?",
    ];
    
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              "💡 Gợi ý câu hỏi:",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: prompts.map((prompt) {
              return GestureDetector(
                onTap: () {
                  _controller.text = prompt;
                  _sendMessage();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.deepOrange.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    prompt,
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Image(height: 30, width: 30,image: NetworkImage("https://upload.wikimedia.org/wikipedia/commons/d/d3/Logo_DAI_NAM.png"),),
            SizedBox(width: 8),
            Text('AI Tư vấn Tài chính'),
          ],
        ),
        actions: [
          if (_messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Xóa lịch sử chat"),
                    content: const Text("Bạn có chắc muốn xóa toàn bộ lịch sử trò chuyện?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Hủy"),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() => _messages.clear());
                          _saveChatHistory();
                          _addWelcomeMessage();
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text("Xóa"),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: _messages.length,
              itemBuilder: (_, i) => _bubble(_messages[i]),
            ),
          ),
          
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text(
                    "AI đang phân tích...",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          
          _buildSuggestedPrompts(),
          
          // Input area
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Nhập câu hỏi về tài chính...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.deepOrange,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}