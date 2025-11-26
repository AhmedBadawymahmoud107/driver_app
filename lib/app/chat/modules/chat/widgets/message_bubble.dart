import 'package:flutter/material.dart';
import '../../../data/models/message_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMine;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isMine ? Colors.blueAccent.withOpacity(0.8) : Colors.grey.shade300,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(10),
            topRight: const Radius.circular(10),
            bottomLeft: isMine ? const Radius.circular(10) : Radius.zero,
            bottomRight: isMine ? Radius.zero : const Radius.circular(10),
          ),
        ),
        child: Column(
          crossAxisAlignment:
          isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.text ?? '',
              style: TextStyle(
                color: isMine ? Colors.white : Colors.black,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.createdAt),
              style: TextStyle(
                color: isMine ? Colors.white70 : Colors.grey.shade700,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return '';
    DateTime time;

    if (timestamp is DateTime) {
      time = timestamp;
    } else if (timestamp is Timestamp) {
      time = timestamp.toDate();
    } else {
      return '';
    }

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }
}

// import 'package:flutter/material.dart';
// import '../../../data/models/message_model.dart';
//
// class MessageBubble extends StatelessWidget {
//   final MessageModel message;
//   final bool isMine;
//
//   const MessageBubble({
//     super.key,
//     required this.message,
//     required this.isMine,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: isMine ? Colors.blueAccent.withOpacity(0.8) : Colors.grey.shade300,
//           borderRadius: BorderRadius.only(
//             topLeft: const Radius.circular(10),
//             topRight: const Radius.circular(10),
//             bottomLeft: isMine ? const Radius.circular(10) : Radius.zero,
//             bottomRight: isMine ? Radius.zero : const Radius.circular(10),
//           ),
//         ),
//         child: Column(
//           crossAxisAlignment:
//           isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//           children: [
//             Text(
//               message.text ?? '',
//               style: TextStyle(
//                 color: isMine ? Colors.white : Colors.black,
//                 fontSize: 16,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               _formatTime(message.timestamp),
//               style: TextStyle(
//                 color: isMine ? Colors.white70 : Colors.grey.shade700,
//                 fontSize: 11,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   String _formatTime(DateTime? time) {
//     if (time == null) return '';
//     final hour = time.hour.toString().padLeft(2, '0');
//     final minute = time.minute.toString().padLeft(2, '0');
//     return "$hour:$minute";
//   }
// }
