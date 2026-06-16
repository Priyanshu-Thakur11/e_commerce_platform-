import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/firebase_collections.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = Uuid();

  /// Create or Get Chat
  /// If productId is provided, try to find an existing chat between the
  /// same participants about the same product. Otherwise reuse any existing
  /// one-to-one chat.
  Future<String> createOrGetChat(String userId, String adminId, {String? productId}) async {
    final query = await _firestore
        .collection(FirebaseCollections.chats)
        .where("participants", arrayContains: userId)
        .get();

    for (var doc in query.docs) {
      List participants = doc['participants'];
      if (participants.contains(adminId)) {
        // If productId is specified, prefer chat docs that match the productId
        if (productId != null) {
          final data = doc.data();
          if (data['productId'] == productId) {
            return doc.id;
          }
        } else {
          return doc.id;
        }
      }
    }

    final chatId = _uuid.v4();

    final chatData = {
      "participants": [userId, adminId],
      "createdAt": FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
    };

    if (productId != null) {
      chatData['productId'] = productId;
    }

    await _firestore.collection(FirebaseCollections.chats).doc(chatId).set(chatData);

    return chatId;
  }

  /// Send Message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    String? message,
    String? imageUrl,
    String type = 'text',
  }) async {
    final messageId = _uuid.v4();

    final msgData = {
      "senderId": senderId,
      "message": message ?? '',
      "imageUrl": imageUrl ?? '',
      "type": type,
      "createdAt": Timestamp.now(),
      'readBy': {senderId: true},
    };

    final batch = _firestore.batch();

    final msgRef = _firestore
        .collection(FirebaseCollections.chats)
        .doc(chatId)
        .collection("messages")
        .doc(messageId);

    batch.set(msgRef, msgData);

    // Update parent chat's lastMessage and updatedAt
    final chatRef = _firestore.collection(FirebaseCollections.chats).doc(chatId);
    batch.update(chatRef, {
      'lastMessage': message ?? (imageUrl != null ? '[Image]' : ''),
      'lastSenderId': senderId,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  /// Listen Messages
  Stream<QuerySnapshot> getMessages(String chatId) {
    return _firestore
        .collection(FirebaseCollections.chats)
        .doc(chatId)
        .collection("messages")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  /// Upload an image file to Firebase Storage and return its download URL.
  /// Accepts a File path (platform-specific XFile.path) and stores it under
  /// chat_images/{chatId}/{timestamp}_{basename}
  Future<String> uploadChatImage(String localPath, String chatId) async {
    final file = File(localPath);
    if (!file.existsSync()) throw Exception('File not found: $localPath');

    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${Uri.file(localPath).pathSegments.last}';
    final ref = FirebaseStorage.instance.ref().child('chat_images').child(chatId).child(fileName);

    await ref.putFile(file);
    final downloadUrl = await ref.getDownloadURL();
    return downloadUrl;
  }

  /// Listen to all chats where the user is a participant
  /// Listen to all chats where the user is a participant
  Stream<QuerySnapshot> getUserChats(String userId, {bool isAdmin = false}) {
    if (isAdmin) {
      // Global admin can see all platform chats perfectly
      return _firestore
          .collection(FirebaseCollections.chats)
          .orderBy('updatedAt', descending: true)
          .snapshots();
    } else {
      return _firestore
          .collection(FirebaseCollections.chats)
          .where('participants', arrayContains: userId)
          .orderBy('updatedAt', descending: true)
          .snapshots();
    }
  }

  /// Mark messages in a chat as read by readerId. This fetches recent unread messages
  /// and sets readBy.<readerId> = true where missing.
  Future<void> markMessagesRead(String chatId, String readerId) async {
    final msgsRef = _firestore.collection(FirebaseCollections.chats).doc(chatId).collection('messages');
    final snapshot = await msgsRef.orderBy('createdAt', descending: false).get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final readBy = (data['readBy'] ?? {}) as Map<String, dynamic>;
      if (readBy[readerId] != true) {
        final docRef = msgsRef.doc(doc.id);
        batch.update(docRef, {'readBy.$readerId': true});
      }
    }

    await batch.commit();
  }
}
