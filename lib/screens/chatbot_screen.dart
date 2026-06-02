import 'package:flutter/material.dart';
// TODO: Sesuaikan path import app_theme.dart di bawah ini sesuai struktur folder projekmu
import '../theme/app_theme.dart'; 
import '../model/chat_message_model.dart';
import '../service/chatbot_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatbotService _chatbotService = ChatbotService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pesan sambutan otomatis dari SIGAP AI
    _messages.add(ChatMessage(
      text: 'Halo! Saya SIGAP AI. Ada kondisi darurat atau panduan mitigasi bencana apa yang ingin Anda tanyakan?',
      isUser: false,
    ));
  }

  Future<void> _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    final reply = await _chatbotService.sendMessage(text);

    setState(() {
      _messages.add(reply);
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menggunakan warna latar belakang seragam dari AppColors proyekmu
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        // Menggunakan kombinasi warna navy dari tema aplikasi asli
        backgroundColor: AppColors.navy,
        elevation: 0,
        title: const Text(
          'SIGAP AI Assistant',
          style: TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold, 
            fontSize: 18
          ),
        ),
        leading: const BackButton(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Reset Percakapan',
            onPressed: () {
              setState(() {
                _chatbotService.clearHistory();
                _messages.clear();
                _messages.add(ChatMessage(
                  text: 'Sesi obrolan telah direset. Ada yang bisa SIGAP AI bantu kembali?',
                  isUser: false,
                ));
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          // Area Daftar Chat
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildChatBubble(msg);
              },
            ),
          ),
          
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.only(left: 20, bottom: 8),
              child: Row(
                children: [
                  Text(
                    'SIGAP AI sedang mengetik...',
                    style: TextStyle(
                      color: AppColors.textMuted, 
                      fontSize: 13, 
                      fontStyle: FontStyle.italic
                    ),
                  ),
                ],
              ),
            ),

          // Kotak input pesan di bagian bawah
          _buildInputArea()
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // KONDISI WARNA BALON CHAT:
          // User: Menggunakan warna biru utama (primary)
          // AI: Menggunakan warna biru lembut (primarySoft)
          color: msg.isUser ? AppColors.primary : AppColors.primarySoft,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(msg.isUser ? 12 : 0),
            bottomRight: Radius.circular(msg.isUser ? 0 : 12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03), 
              blurRadius: 2, 
              offset: const Offset(0, 1)
            )
          ]
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75
        ),
        child: Text(
          msg.text,
          style: TextStyle(
            // Teks user berwarna putih, teks AI berwarna gelap (textDark)
            color: msg.isUser ? Colors.white : AppColors.textDark, 
            fontSize: 15
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 8, top: 8, bottom: 16),
      color: AppColors.surface,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _handleSend(),
              style: const TextStyle(color: AppColors.textDark, fontSize: 15),
              decoration: const InputDecoration(
                hintText: 'Tanyakan panduan keselamatan...',
                // Kita gunakan setelan input yang bersih di sini agar menyatu dengan kolom
                filled: true,
                fillColor: AppColors.fieldFill,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send_rounded, color: AppColors.primary),
            onPressed: _handleSend,
          ),
        ],
      ),
    );
  }
}