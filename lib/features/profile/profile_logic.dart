import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/routes/app_routes.dart';

import '../../core/services/auth_service.dart';
import '../../data/models/user_model.dart';
import '../../themes/colors.dart';
import '../../utils/app_dialog.dart';
import 'edit_profile/widget/contact_sheet.dart';
import 'profile_state.dart';

class ProfileLogic extends GetxController {
  final ProfileState state = ProfileState();
  final _auth = AuthService();
  final _db = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void onInit() {
    super.onInit();
    listenUser();
    fetchStats();
  }

  void openContact(String phone) => ContactSheet.show(phone);

  void listenUser() {
    _db
        .collection('users')
        .doc(_uid)
        .snapshots()
        .listen((doc) {
      if (doc.exists) {
        state.user.value = UserModel.fromFirestore(doc);
        state.isLoading.value = false;
      }
    });
  }

  Future<void> fetchStats() async {
    final projectSnap = await _db
        .collection('projects')
        .where('is_deleted', isEqualTo: false)
        .get();
    state.projectCount.value = projectSnap.docs
        .where((doc) {
      final members = List<Map<String, dynamic>>.from(
          doc['members'] ?? []);
      return members.any((m) => m['uid'] == _uid);
    }).length;

    int taskCount = 0;
    for (final project in projectSnap.docs) {
      final taskSnap = await _db
          .collection('projects')
          .doc(project.id)
          .collection('tasks')
          .where('is_deleted', isEqualTo: false)
          .where('assignee_id', isEqualTo: _uid)
          .where('status', whereIn: ['todo', 'in_progress'])
          .get();
      taskCount += taskSnap.docs.length;
    }
    state.activeTaskCount.value = taskCount;
  }

  void goToEdit() => Get.toNamed(Routes.EDIT_PROFILE);

  void logout() {
    AppDialog.show(
      icon: Icons.logout_rounded,
      iconColor: AppColors.danger,
      iconBg: AppColors.danger.withOpacity(0.1),
      title: 'Keluar',
      message: 'Yakin ingin keluar dari akun?',
      cancelLabel: 'Batal',
      confirmLabel: 'Keluar',
      confirmColor: AppColors.danger,
      onCancel: () => Get.back(),
      onConfirm: () async {
        Get.back();
        await _auth.logout();
      },
    );
  }
}
