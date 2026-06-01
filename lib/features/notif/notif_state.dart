import 'package:get/get.dart';

import '../../data/models/notif_model.dart';

class NotifState {
  final selectedFilter = 0.obs;
  final isLoading = true.obs;
  final notifs = <NotifModel>[].obs;
}
