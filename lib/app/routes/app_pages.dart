import 'package:get/get.dart';

import '../Binding/EditProfileBinding.dart';
import '../Binding/MainBinding.dart';
import '../Binding/add_vehicle_binding.dart';
import '../Binding/available_loads_binding.dart';
import '../Binding/chat_binding.dart';
import '../Binding/documents_binding.dart';
import '../Binding/earnings_binding.dart';
import '../Binding/home_binding.dart';
import '../Binding/load_details_binding.dart';
import '../Binding/my_bids_binding.dart';
import '../Binding/notifications_binding.dart';
import '../Binding/onboarding_binding.dart';
import '../Binding/profile_binding.dart';
import '../Binding/register_binding.dart';
import '../Binding/settings_binding.dart';
import '../Binding/shipment_details_binding.dart';
import '../Binding/shipments_binding.dart';
import '../Binding/splash_binding.dart';
import '../Binding/support_binding.dart';
import '../Binding/vehicle_binding.dart';
import '../Binding/login_binding.dart' hide MainBinding;

import '../chat/binding/ChatListBinding.dart';
import '../chat/binding/chat_binding.dart';
import '../chat/modules/chat/controllers/chat_controller.dart';
import '../chat/modules/chat/views/chat_list_screen.dart';
import '../chat/modules/chat/views/chat_screen.dart';
import '../controllers/VehicleInfoController.dart';
import '../controllers/DocumentsController.dart';
import '../controllers/TripHistoryController.dart';
import '../controllers/SettingsController.dart';
import '../controllers/HelpController.dart';
import '../controllers/ContactController.dart';
import '../controllers/AboutController.dart';

import '../modules/AboutView.dart';
import '../modules/AddVehicleView.dart';
import '../modules/ContactView.dart';
import '../modules/DocumentsView.dart';
import '../modules/HelpView.dart';
import '../modules/MainView.dart';
import '../modules/SettingsView.dart';
import '../modules/SplashView.dart';
import '../modules/TripHistoryView.dart';
import '../modules/VehicleInfoView.dart';
import '../modules/available_loads_view.dart';
import '../modules/home_view.dart';
import '../modules/login_view.dart';
import '../modules/my_bids_view.dart';
import '../modules/onboarding_view.dart';
import '../modules/register_view.dart';
import '../modules/pending_verification_view.dart';
import '../modules/shipments_view.dart';
import '../modules/load_details_view.dart';
import '../modules/profile_view.dart';
import '../modules/edit_profile_view.dart';
import '../modules/shipment_details_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;
  // static const INITIAL = Routes.ChatListScreen;

  static final routes = [
    GetPage(
      name: _Paths.ChatScreen,
      page: () {
        final args = Get.arguments ?? {};
        return ChatScreen(
          chatId: args['chatId'] ?? '',
          currentUserId: args['currentUserId'] ?? '',
          receiverId: args['receiverId'] ?? '',
          receiverName: args['receiverName'] ?? 'مستخدم',
          receiverImage: args['receiverImage'],
        );
      },
      binding: BindingsBuilder(() {
        final args = Get.arguments ?? {};
        Get.lazyPut(
          () => ChatController(
            chatId: args['chatId'] ?? '',
            currentUserId: args['currentUserId'] ?? '',
            receiverId: args['receiverId'] ?? '',
            receiverToken: args['receiverToken'],
          ),
        );
      }),
      transition: Transition.fade,
    ),

    GetPage(
      name: _Paths.ChatListScreen,
      page: () => ChatListScreen(),
      binding: ChatListBinding(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fade,
    ),
    GetPage(
      name: _Paths.ONBOARDING,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => const RegisterScreen(),
      binding: RegisterBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.PENDING_VERIFICATION,
      page: () => const PendingVerificationView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.MAIN,
      page: () => const MainView(),
      binding: MainBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.LOAD_DETAILS,
      page: () => const LoadDetailsView(),
      binding: LoadDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.SHIPMENTS,
      page: () => const ShipmentsView(),
      binding: ShipmentsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.SHIPMENT_DETAILS,
      page: () => ShipmentDetailsView(
        loadId: Get.arguments['loadId'] ?? Get.arguments['shipmentId'] ?? '',
      ),
      binding: ShipmentDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.EDIT_PROFILE,
      page: () => const EditProfileView(),
      binding: EditProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.VEHICLE_INFO,
      page: () => const VehicleInfoView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VehicleInfoController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.DOCUMENTS,
      page: () => const DocumentsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => DocumentsController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.TRIP_HISTORY,
      page: () => const TripHistoryView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => TripHistoryController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.SETTINGS,
      page: () => const SettingsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SettingsController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.HELP,
      page: () => const HelpView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => HelpController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.CONTACT,
      page: () => const ContactView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ContactController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.ABOUT,
      page: () => const AboutView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AboutController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.VEHICLE,
      page: () => const VehicleInfoView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VehicleInfoController());
      }),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.ADD_VEHICLE,
      page: () => const AddVehicleView(),
      binding: AddVehicleBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
