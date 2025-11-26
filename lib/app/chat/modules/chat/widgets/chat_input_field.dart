import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
//
// class ChatInputField extends StatelessWidget {
//   final ChatController controller;
//
//   const ChatInputField({super.key, required this.controller});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade100,
//         border: const Border(top: BorderSide(color: Colors.grey)),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: controller.messageTextController,
//               decoration: const InputDecoration(
//                 hintText: 'اكتب رسالة...',
//                 border: InputBorder.none,
//               ),
//               onSubmitted: (_) => controller.sendMessage(),
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.send, color: Colors.blueAccent),
//             onPressed: controller.sendMessage,
//           ),
//         ],
//       ),
//     );
//   }
// }
class ChatInputField extends StatelessWidget {
  final ChatController controller;

  const ChatInputField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final TextEditingController messageTextController = TextEditingController();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: const Border(top: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: messageTextController,
              decoration: const InputDecoration(
                hintText: 'اكتب رسالة...',
                border: InputBorder.none,
              ),
              onSubmitted: (_) {
                final text = messageTextController.text.trim();
                if (text.isNotEmpty) {
                  controller.sendMessage(text);
                  messageTextController.clear();
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blueAccent),
            onPressed: () {
              final text = messageTextController.text.trim();
              if (text.isNotEmpty) {
                controller.sendMessage(text);
                messageTextController.clear();
              }
            },
          ),
        ],
      ),
    );
  }
}
