import 'package:get/get.dart';
import 'package:taskora/features/profile/edit_profile/edit_profile_logic.dart';
import 'package:taskora/features/profile/profile_logic.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditProfileLogic>(() => EditProfileLogic());
    Get.lazyPut<ProfileLogic>(() => ProfileLogic());
  }
}
