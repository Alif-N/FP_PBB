import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../model/chat_message_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ChatbotService {
  // API Key Gemini dibaca dari file .env (GEMINI_API_KEY).
  static final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
  
  late final GenerativeModel _model;
  ChatSession? _chatSession;

  ChatbotService() {
    _model = GenerativeModel(
      model: 'gemini-2.5-flash', // Menggunakan model flash yang cepat dan ringan
      apiKey: _apiKey,
      // Logika Instruksi Sistem untuk mengunci kelakuan AI agar fokus ke tema SIGAP
      systemInstruction: Content.system(
        'Kamu adalah SIGAP AI, yang memiliki kepnjangan "Asisten Tanggap Darurat dan Mitigasi Bencana Pintar. '
        'Tugas utamanya adalah memberikan panduan pertolongan pertama, langkah menyelamatkan diri '
        'saat bencana (seperti gempa, banjir, tsunami, longsor), dan edukasi keselamatan. '
        'Jawablah dengan singkat, padat, tenang, dan mudah dipahami dalam situasi panik. '
        'Jika user bertanya hal di luar bencana, mitigasi, atau keselamatan, tolak dengan '
        'sopan dan ingatkan mereka untuk tetap fokus pada keselamatan.'
      ),
    );
    
    // Memulai sesi obrolan baru agar AI mengingat konteks chat sebelumnya
    _chatSession = _model.startChat();
  }

  /// Fungsi untuk mengirim pesan ke Gemini dan menerima balasan teks
  Future<ChatMessage> sendMessage(String text) async {
    try {
      _chatSession ??= _model.startChat();

      // Menembak API secara asinkronus (menunggu balasan dari server)
      final response = await _chatSession!.sendMessage(Content.text(text));
      final responseText = response.text ?? 'Maaf, SIGAP AI mengalami kendala koneksi. Tetap utamakan keselamatan Anda.';
      
      return ChatMessage(text: responseText, isUser: false);
    } catch (e) {
      // Proteksi error jika kuota habis atau internet terputus
      debugPrint("ERROR GEMINI API: $e");

      return ChatMessage(
        text: 'Gagal terhubung ke pusat server SIGAP AI. Silakan periksa koneksi internet Anda.', 
        isUser: false
      );
    }
  }

  /// Reset percakapan jika user ingin memulai chat dari awal
  void clearHistory() {
    _chatSession = _model.startChat();
  }
}