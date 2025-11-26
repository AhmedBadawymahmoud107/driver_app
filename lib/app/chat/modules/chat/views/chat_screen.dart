import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/message_model.dart';
import '../controllers/chat_controller.dart';

class ChatScreen extends StatelessWidget {
  final String chatId;
  final String currentUserId;
  final String receiverId;
  final String receiverName;
  final String? receiverImage;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.currentUserId,
    required this.receiverId,
    required this.receiverName,
    this.receiverImage,
  });

  @override
  Widget build(BuildContext context) {
    final ChatController controller = Get.put(ChatController(
      chatId: chatId,
      currentUserId: currentUserId,
      receiverId: receiverId,
    ));

    final TextEditingController messageTextController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage:
              receiverImage != null ? NetworkImage(receiverImage!) : null,
              child: receiverImage == null ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 10),
            Text(receiverName),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.isSending.value) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView.builder(
                reverse: false,
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];
                  final bool isMine = message.senderId == currentUserId;

                  return Align(
                    alignment:
                    isMine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isMine
                            ? Colors.blueAccent.withOpacity(0.8)
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        message.text ?? '',
                        style: TextStyle(
                          color: isMine ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageTextController,
                    decoration: const InputDecoration(
                      hintText: 'اكتب رسالة...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  color: Colors.blue,
                  onPressed: () {
                    final text = messageTextController.text;
                    if (text.trim().isEmpty) return;
                    controller.sendMessage(text);
                    messageTextController.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
