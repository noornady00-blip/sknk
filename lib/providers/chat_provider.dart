import 'package:flutter/material.dart';
import '../core/models/message_model.dart';
import '../core/services/chat_service.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<MessageModel> getMessages(String conversationId) {
    return _chatService.getMessages(conversationId);
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    await _chatService.sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      receiverId: receiverId,
      text: text,
    );
    notifyListeners();
  }
}

