import 'package:chat_mini_curso/controllers/chats_controller.dart';
import 'package:chat_mini_curso/models/chat.dart';
import 'package:chat_mini_curso/screens/chat_messages_page.dart';
import 'package:chat_mini_curso/screens/login_page.dart';
import 'package:flutter/material.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  final controller = ChatsController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chats'),
        actions: [
          IconButton(
            onPressed: () async {
              await controller.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              }
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: StreamBuilder(
          stream: controller.stream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            }

            if (!snapshot.hasData ||
                snapshot.data == null ||
                snapshot.data!.docs.isEmpty) {
              return Text('Nenhum chat encontrado');
            }

            return ListView.builder(
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final document = snapshot.data!.docs[index];
                final chat = Chat.fromJson(
                  document.data() as Map<String, dynamic>,
                );
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    title: Text(controller.getChatName(chat)),
                    subtitle: Text(
                      chat.createdAt.toDate().toLocal().toString(),
                    ),
                    tileColor: Theme.of(context).colorScheme.primaryFixed,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              ChatMessagesPage(chat: chat, chatId: document.id),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final emailController = TextEditingController();
          await showDialog(
            context: context,
            builder: (context) {
              bool loading = false;
              return StatefulBuilder(
                builder: (context, setState) {
                  return AlertDialog(
                    title: Text('Criar chat'),
                    content: TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'E-mail',
                        labelText: 'E-mail',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () async {
                                setState(() {
                                  loading = true;
                                });
                                final result = await controller.createChat(
                                  emailController.text,
                                );
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                  if (result['success']) {
                                    final chat = Chat.fromJson(
                                      result['chat'] as Map<String, dynamic>,
                                    );
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => ChatMessagesPage(
                                          chat: chat,
                                          chatId: result['chat_id'],
                                        ),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(result['message']),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                        child: loading
                            ? CircularProgressIndicator()
                            : Text('Criar'),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
