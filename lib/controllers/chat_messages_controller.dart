import 'package:chat_mini_curso/models/chat.dart';
import 'package:chat_mini_curso/models/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter/material.dart';

class ChatMessagesController {
  final _collection = FirebaseFirestore.instance.collection('chat_messages');
  final _collectionUsers = FirebaseFirestore.instance.collection('users');
  final _firebaseAuth = auth.FirebaseAuth.instance;
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  User? _user;
  final String chatId;

  ChatMessagesController({required this.chatId});

  _initUser() async {
    await _collectionUsers
        .doc(_firebaseAuth.currentUser!.uid)
        .get()
        .then((value) => _user = User.fromJson(value.data()!));
  }

  String getChatName(Chat chat) {
    if (chat.user1.email == _firebaseAuth.currentUser!.email) {
      return chat.user2.name;
    } else {
      return chat.user1.name;
    }
  }

  bool isMe(String email) {
    return email == _firebaseAuth.currentUser!.email;
  }

  Future<void> sendMessage(String chatId) async {
    if (_user == null) {
      await _initUser();
    }
    await _collection.add({
      'chatId': chatId,
      'message': messageController.text,
      'createdAt': Timestamp.now(),
      'user': _user!.toJson(),
    });
  }

  Stream<QuerySnapshot> get stream => _collection
      .where('chatId', isEqualTo: chatId)
      .orderBy('createdAt')
      .snapshots();
}
