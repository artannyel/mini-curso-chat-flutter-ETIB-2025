import 'package:chat_mini_curso/models/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  late User user;
  late String message;
  late String chatId;
  late Timestamp createdAt;

  ChatMessage({
    required this.user,
    required this.message,
    required this.chatId,
    required this.createdAt,
  });

  ChatMessage.fromJson(Map<String, dynamic> json) {
    user = User.fromJson(json['user']);
    message = json['message'];
    chatId = json['chatId'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'message': message,
      'chatId': chatId,
      'createdAt': createdAt,
    };
  }
}
