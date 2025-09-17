import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../model/message.dart';




class ChatbotViewModel extends ChangeNotifier {
  final List<Message> _messages = [];
  bool _isLoading = false;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;

  static const String _apiKey = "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";
  static const String apiUrl = "https://openrouter.ai/api/v1/chat/completions";

  ChatbotViewModel() {
    _messages.add(
      Message(
        id: _generateId(),
        content: "Hello! I am your AI Assistant. How can I help you today?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        Random().nextInt(1000).toString();
  }

  Future<void> sendMessage(String userInput) async {
    if (userInput.trim().isEmpty) return;

    _messages.add(
      Message(
        id: _generateId(),
        content: userInput,
        isUser: true,
        timestamp: DateTime.now(),
      ),
    );
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _callOpenRouterAPI(userInput);
      _messages.add(
        Message(
          id: _generateId(),
          content: response,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    } catch (e) {
      _messages.add(
        Message(
          id: _generateId(),
          content: "⚠️ Sorry, I could not process your request. Please try again.",
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> _callOpenRouterAPI(String message) async {
    final headers = {
      "Authorization": "Bearer $_apiKey",
      "Content-Type": "application/json",
      "HTTP-Referer": "https://your-app.com",
      "X-Title": "AI Chat Assistant",
    };

    final body = jsonEncode({
      "model": "deepseek/deepseek-r1:free",
      "messages": [
        {"role": "system", "content": "You are a helpful AI Assistant."},
        {"role": "user", "content": message},
      ],
      "max_tokens": 2000,
      "temperature": 0.7,
    });

    final response =
    await http.post(Uri.parse(apiUrl), headers: headers, body: body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["choices"][0]["message"]["content"];
    } else {
      throw Exception("Failed: ${response.statusCode}");
    }
  }
}
