import 'package:chat_mini_curso/controllers/chat_messages_controller.dart';
import 'package:chat_mini_curso/models/chat.dart';
import 'package:chat_mini_curso/models/chat_message.dart';
import 'package:flutter/material.dart';

class ChatMessagesPage extends StatefulWidget {
  final Chat chat;
  final String chatId;

  const ChatMessagesPage({super.key, required this.chat, required this.chatId});

  @override
  State<ChatMessagesPage> createState() => _ChatMessagesPageState();
}

class _ChatMessagesPageState extends State<ChatMessagesPage> {
  late ChatMessagesController controller;

  @override
  void initState() {
    super.initState();
    controller = ChatMessagesController(chatId: widget.chatId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(controller.getChatName(widget.chat))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: StreamBuilder(
                  stream: controller.stream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData ||
                        snapshot.data == null ||
                        snapshot.data!.docs.isEmpty) {
                      return Center(child: Text('Nenhuma mensagem encontrada'));
                    }

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (controller.scrollController.hasClients) {
                        controller.scrollController.jumpTo(
                          controller.scrollController.position.maxScrollExtent,
                        );
                      }
                    });

                    return ListView.builder(
                      controller: controller.scrollController,
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        final document = snapshot.data!.docs[index];
                        final message = ChatMessage.fromJson(
                          document.data() as Map<String, dynamic>,
                        );
                        return _buildMessage(message: message);
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.messageController,
                        decoration: InputDecoration(
                          hintText: 'Digite uma mensagem',
                          labelText: 'Mensagem',
                        ),
                        keyboardType: TextInputType.multiline,
                        maxLines: 5,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                    IconButton.filled(
                      onPressed: () async {
                        await controller.sendMessage(widget.chatId);
                        controller.messageController.clear();
                      },
                      icon: Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessage({required ChatMessage message}) {
    final isMe = controller.isMe(message.user.email);

    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isMe
                ? Theme.of(context).colorScheme.primary
                : Colors.grey[300],
            borderRadius: BorderRadius.only(
              topLeft: isMe ? Radius.circular(12) : Radius.zero,
              topRight: isMe ? Radius.zero : Radius.circular(12),
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
          ),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.7,
          ),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Text(
            message.message.trim(),
            style: TextStyle(color: isMe ? Colors.white : Colors.black87),
          ),
        ),
      ],
    );
  }
}
