
import 'package:get/get.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/services/firebase_service.dart';

class ChatListController extends GetxController {
  final ChatRepository _chatRepository = ChatRepository();
  final UserRepository _userRepository = UserRepository();
  final FirebaseService _firebaseService = FirebaseService();

  RxList<ChatModel> chats = <ChatModel>[].obs;
  RxMap<String, UserModel> usersCache = <String, UserModel>{}.obs;
  var isLoading = false.obs;

  String? currentUserId;

  @override
  void onInit() {
    super.onInit();
    _initController();
  }

  Future<void> _initController() async {
    isLoading.value = true;

    // انتظر FirebaseAuth لحد ما يجهز الـ user الحالي
    await Future.delayed(const Duration(seconds: 1));

    currentUserId = _firebaseService.currentUserId;

    if (currentUserId == null) {
      print("⚠️ لم يتم العثور على مستخدم حالي بعد تسجيل الدخول");
      isLoading.value = false;
      return;
    }

    print("✅ currentUserId = $currentUserId");
    listenToChats();
  }


  void listenToChats() {
    if (currentUserId == null) {
      // ما نعملش استماع لو مفيش user
      print("⚠️ مفيش مستخدم حالي، الاستماع للمحادثات متوقف");
      return;
    }

    print("👂 استماع للمحادثات الخاصة بـ $currentUserId"); // ⬅️ أضف السطر ده هنا

    isLoading.value = true;
    _chatRepository.getUserChats(currentUserId!).listen((chatList) {
      print("📩 تم جلب ${chatList.length} محادثة من Firestore"); // كمان مفيد تضيفه
      chats.value = chatList;
      _fetchUsersForChats(chatList);
      isLoading.value = false;
    }, onError: (err) {
      print("❌ خطأ أثناء الاستماع: $err");
      isLoading.value = false;
    });
  }


  Future<void> _fetchUsersForChats(List<ChatModel> chatList) async {
    for (final chat in chatList) {
      // كل chat.users مفروض تكون List<String>
      for (final u in chat.users) {
        final userId = u.toString();
        if (userId == currentUserId) continue;
        if (!usersCache.containsKey(userId)) {
          try {
            final user = await _userRepository.getUserById(userId);
            if (user != null) {
              usersCache[userId] = user;
            }
          } catch (_) {
            // تجاهل الأخطاء أو سجلها
          }
        }
      }
    }
    // force update
    usersCache.refresh();
  }

  /// يرجّع الـ user اللي هو الطرف الثاني في المحادثة (موجود في الــ cache لو متوفر)
  UserModel? getOtherUser(ChatModel chat) {
    try {
      final otherId = chat.users.firstWhere((id) => id != currentUserId).toString();
      return usersCache[otherId];
    } catch (e) {
      return null;
    }
  }

  /// فورمات وقت آخر رسالة (يقبل Timestamp أو DateTime أو null)
  String formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    DateTime time;
    if (timestamp is DateTime) {
      time = timestamp;
    } else if (timestamp is Map && timestamp.containsKey('_seconds')) {
      // حالة تأتي من JSON representation
      final secs = timestamp['_seconds'] as int;
      time = DateTime.fromMillisecondsSinceEpoch(secs * 1000);
    } else {
      try {
        // Firestore Timestamp
        // ignore: avoid_dynamic_calls
        time = (timestamp as dynamic).toDate() as DateTime;
      } catch (e) {
        return '';
      }
    }
    final hour = time.hour.toString().padLeft(2, '0');
    final min = time.minute.toString().padLeft(2, '0');
    return '$hour:$min';
  }
}
