import 'package:get/get.dart';

import '../../data/models/user_model.dart';

class ProfileState {
  final isNotifOn = true.obs;
  final user = Rxn<UserModel>();
  final isLoading = true.obs;

  final projectCount = 0.obs;
  final activeTaskCount = 0.obs;
}
