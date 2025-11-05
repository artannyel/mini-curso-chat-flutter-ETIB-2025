import 'package:chat_mini_curso/models/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Chat {
  late User user1;
  late User user2;
  late Timestamp createdAt;

  Chat({required this.user1, required this.user2, required this.createdAt});

  Chat.fromJson(Map<String, dynamic> json) {
    user1 = User.fromJson(json['user1']);
    user2 = User.fromJson(json['user2']);
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    return {
      'user1': user1.toJson(),
      'user2': user2.toJson(),
      'createdAt': createdAt,
    };
  }
}
