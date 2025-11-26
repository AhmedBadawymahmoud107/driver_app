
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/models/user_model.dart';
import '../controllers/chat_list_controller.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});
  @override
  Widget build(BuildContext context) {

    final ChatListController controller = Get.put(ChatListController());

    // 🔹 كود مؤقت لاختبار الاتصال بـ Firestore
    FirebaseFirestore.instance
        .collection('chats')
        .get()
        .then((snapshot) {
      print("عدد الدوكمنتات: ${snapshot.docs.length}");
      for (var doc in snapshot.docs) {
        print("doc id: ${doc.id}, data: ${doc.data()}");
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('المحادثات'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.chats.isEmpty) {
          return const Center(child: Text('لا توجد محادثات بعد.'));
        }

        return ListView.builder(
          itemCount: controller.chats.length,
          itemBuilder: (context, index) {
            final ChatModel chat = controller.chats[index];
            final UserModel? receiver = controller.getOtherUser(chat);

            final avatar = receiver?.profileImage;
            final name = receiver?.name ?? 'مستخدم';

            return ListTile(
              leading: CircleAvatar(
                backgroundImage: avatar != null && avatar.isNotEmpty
                    ? NetworkImage(avatar)
                    : null,
                child: avatar == null || avatar.isEmpty
                    ? const Icon(Icons.person)
                    : null,
              ),
              title: Text(name),
              subtitle: Text(chat.lastMessage == null || chat.lastMessage!.isEmpty
                  ? 'ابدأ المحادثة الآن'
                  : chat.lastMessage!),
              trailing: Text(controller.formatTimestamp(chat.lastMessageAt)),
              onTap: () {
                final otherId = chat.users
                    .firstWhere((id) => id != controller.currentUserId)
                    .toString();
                Get.to(() => ChatScreen(
                  chatId: chat.id,
                  currentUserId: controller.currentUserId ?? '',
                  receiverId: otherId,
                  receiverName: receiver?.name ?? 'مستخدم',
                  receiverImage: receiver?.profileImage,
                ));
              },
            );
          },
        );
      }),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //
  //   final ChatListController controller = Get.put(ChatListController());
  //
  //   return Scaffold(
  //     appBar: AppBar(
  //       title: const Text('المحادثات'),
  //       centerTitle: true,
  //     ),
  //     body: Obx(() {
  //       if (controller.isLoading.value) {
  //         return const Center(child: CircularProgressIndicator());
  //       }
  //
  //       if (controller.chats.isEmpty) {
  //         return const Center(child: Text('لا توجد محادثات بعد.'));
  //       }
  //
  //       return ListView.builder(
  //         itemCount: controller.chats.length,
  //         itemBuilder: (context, index) {
  //           final ChatModel chat = controller.chats[index];
  //           final UserModel? receiver = controller.getOtherUser(chat);
  //
  //           // لو الـ receiver لسه مش في الكاش، نعرض عنصر مؤقت ونحاول نجيبها لاحقًا
  //           final avatar = receiver?.profileImage;
  //           final name = receiver?.name ?? 'مستخدم';
  //
  //           return ListTile(
  //             leading: CircleAvatar(
  //               backgroundImage:
  //               avatar != null && avatar.isNotEmpty ? NetworkImage(avatar) : null,
  //               child: avatar == null || avatar.isEmpty ? const Icon(Icons.person) : null,
  //             ),
  //             title: Text(name),
  //             subtitle: Text(chat.lastMessage == null || chat.lastMessage!.isEmpty
  //                 ? 'ابدأ المحادثة الآن'
  //                 : chat.lastMessage!),
  //             trailing: Text(controller.formatTimestamp(chat.lastMessageAt)),
  //             onTap: () {
  //               final otherId = chat.users.firstWhere((id) => id != controller.currentUserId).toString();
  //               Get.to(() => ChatScreen(
  //                 chatId: chat.id,
  //                 currentUserId: controller.currentUserId ?? '',
  //                 receiverId: otherId,
  //                 receiverName: receiver?.name ?? 'مستخدم',
  //                 receiverImage: receiver?.profileImage,
  //               ));
  //             },
  //           );
  //         },
  //       );
  //     }),
  //   );
  // }
}
