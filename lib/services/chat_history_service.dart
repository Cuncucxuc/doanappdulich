import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';

/// Service lưu và đọc lịch sử chat AI
class ChatHistoryService {
  static const String _keyHistory = 'chat_history';
  static const int _maxMessages = 100; // Giới hạn lưu 100 tin nhắn

  /// Lưu danh sách tin nhắn
  Future<void> saveMessages(List<ChatMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    // Chỉ lưu tối đa _maxMessages tin nhắn gần nhất
    final toSave = messages.length > _maxMessages
        ? messages.sublist(messages.length - _maxMessages)
        : messages;
    final jsonList = toSave.map((m) => m.toJson()).toList();
    await prefs.setString(_keyHistory, jsonEncode(jsonList));
  }

  /// Đọc lịch sử tin nhắn
  Future<List<ChatMessage>> loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyHistory);
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final jsonList = jsonDecode(jsonStr) as List;
      return jsonList
          .map((j) => ChatMessage.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Xóa lịch sử
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHistory);
  }
}
