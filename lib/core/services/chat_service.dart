import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/message_model.dart';
import 'firebase_service.dart';

class ChatService {
  final FirebaseService _firebaseService = FirebaseService();
  final Map<String, List<MessageModel>> _cachedMessages = {};

  ChatService();

  List<MessageModel> getMessages(String conversationId) {
    return _cachedMessages[conversationId] ?? [];
  }

  FirebaseFirestore? get _firestore =>
      _firebaseService.firestore ??
      (_firebaseService.isInitialized ? FirebaseFirestore.instance : null);

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    if (senderId.trim().isEmpty || text.trim().isEmpty) return;

    final msg = MessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: senderId,
      receiverId: receiverId,
      text: text,
      timestamp: DateTime.now(),
    );

    if (!_cachedMessages.containsKey(conversationId)) {
      _cachedMessages[conversationId] = [];
    }
    _cachedMessages[conversationId]!.add(msg);

    try {
      final firestore = _firestore;
      if (firestore != null) {
        final participants = <String>{
          senderId,
          if (receiverId.trim().isNotEmpty) receiverId,
        }.toList();

        // Upsert conversation metadata with participants first so subcollection
        // rules can verify sender membership atomically.
        await firestore.collection('conversations').doc(conversationId).set({
          'participants': participants,
          'lastMessage': text,
          'lastMessageTime': msg.timestamp.toIso8601String(),
        }, SetOptions(merge: true));

        await firestore
            .collection('conversations')
            .doc(conversationId)
            .collection('messages')
            .doc(msg.id)
            .set(msg.toMap());
      }
    } catch (e) {
      debugPrint('Firestore chat sync: $e');
    }
  }
}

