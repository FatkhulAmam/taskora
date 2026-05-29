import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../utils/app_snackbar.dart';
import 'edit_profile_state.dart';

class EditProfileLogic extends GetxController {
  final EditProfileState state = EditProfileState();
  final _db = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final doc = await _db.collection('users').doc(_uid).get();
    final data = doc.data()!;
    state.nameController.text = data['name'] ?? '';
    state.emailController.text = data['email'] ?? '';
    state.contactController.text = data['phone'] ?? '';

    state.nameObs.value = state.nameController.text;
    state.nameController.addListener(() {
      state.nameObs.value = state.nameController.text;
    });
  }

  Future<void> save() async {
    if (!state.formKey.currentState!.validate()) return;
    state.isLoading.value = true;
    try {
      await _db.collection('users').doc(_uid).update({
        'name' : state.nameController.text.trim(),
        'phone': state.contactController.text.trim(),
      });
      Get.back();
      AppSnackbar.success('Berhasil', 'Profil berhasil diperbarui');
    } catch (e) {
      AppSnackbar.error('Gagal', 'Gagal memperbarui profil: $e');
    } finally {
      state.isLoading.value = false;
    }
  }

  @override
  void onClose() {
    state.nameController.dispose();
    state.emailController.dispose();
    state.contactController.dispose();
    super.onClose();
  }
}
