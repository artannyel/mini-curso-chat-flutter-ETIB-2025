import 'package:chat_mini_curso/models/chat.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatsController {
  final _firebaseAuth = FirebaseAuth.instance;
  final _collection = FirebaseFirestore.instance.collection('chats');
  final _collectionUsers = FirebaseFirestore.instance.collection('users');

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  Future<Map<String, dynamic>> createChat(String email) async {
    final userReceive = await _collectionUsers
        .where('email', isEqualTo: email)
        .get();

    if (userReceive.docs.isNotEmpty) {
      final userSend = await _collectionUsers
          .doc(_firebaseAuth.currentUser!.uid)
          .get();
      final chatData = {
        'user1': userSend.data(),
        'user2': userReceive.docs.first.data(),
        'createdAt': Timestamp.now(),
        'participants': [
          userSend.data()!['email'],
          userReceive.docs.first.data()['email'],
        ],
      };
      final chat = await _collection.add(chatData);

      return {'success': true, 'chat': chatData, 'chat_id': chat.id};
    }

    return {'success': false, 'message': 'Usuário não encontrado'};
  }

  Stream<QuerySnapshot> get stream => _collection
      .where('participants', arrayContains: _firebaseAuth.currentUser!.email)
      //.orderBy('createdAt', descending: true)
      .snapshots();

  String getChatName(Chat chat) {
    if (chat.user1.email == _firebaseAuth.currentUser!.email) {
      return chat.user2.name;
    } else {
      return chat.user1.name;
    }
  }
}
