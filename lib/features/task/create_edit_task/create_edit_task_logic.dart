import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/colors.dart';
import 'create_edit_task_state.dart';

class CreateEditTaskLogic extends GetxController {
  final CreateEditTaskState state = CreateEditTaskState();

  @override
  void onInit() {
    super.onInit();
    state.isEdit.value = Get.arguments['isEdit'];
  }

  // ─── Init for Edit ───────────────────────────────────
  void initForEdit({
    required String nama,
    required String deskripsi,
    required int assigneeIndex,
    required int priorityIndex,
    required DateTime mulai,
    required DateTime selesai,
  }) {
    state.namaController.text = nama;
    state.deskripsiController.text = deskripsi;
    state.selectedAssigneeIndex.value = assigneeIndex;
    state.selectedPriority.value = priorityIndex;
    state.tanggalMulai.value = mulai;
    state.tanggalSelesai.value = selesai;
  }

  // ─── Methods ─────────────────────────────────────────
  String formatDate(DateTime date) =>
      '${date.day} ${state.months[date.month - 1]} ${date.year}';

  void selectPriority(int index) => state.selectedPriority.value = index;

  void toggleAssigneeDropdown() => state.isAssigneeDropdownOpen.toggle();

  void selectAssignee(int index) {
    state.selectedAssigneeIndex.value = index;
    state.isAssigneeDropdownOpen.value = false;
  }

  Future<void> pickDate(BuildContext context, {required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart
          ? state.tanggalMulai.value
          : state.tanggalSelesai.value,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: AppColors.textWhite,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    if (isStart) {
      state.tanggalMulai.value = picked;
    } else {
      state.tanggalSelesai.value = picked;
    }
  }

  // ─── Validator ───────────────────────────────────────
  String? validateNama(String? val) {
    if (val == null || val.trim().isEmpty)
      return 'Nama task tidak boleh kosong';
    return null;
  }

  Future<void> handleSubmit({required bool isEdit}) async {
    if (!state.formKey.currentState!.validate()) return;
    state.isLoading.value = true;
    try {
      // TODO: Integrasi Firestore
      await Future.delayed(const Duration(seconds: 1));
      Get.back();
      Get.snackbar(
        isEdit ? 'Task Diperbarui' : 'Task Dibuat',
        isEdit
            ? 'Perubahan berhasil disimpan'
            : 'Task baru berhasil ditambahkan',
        backgroundColor: AppColors.primaryBg,
        colorText: AppColors.primaryDark,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );
    } catch (_) {
      Get.snackbar(
        'Gagal',
        'Terjadi kesalahan, coba lagi',
        backgroundColor: AppColors.dangerBg,
        colorText: AppColors.danger,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );
    } finally {
      state.isLoading.value = false;
    }
  }

  @override
  void onClose() {
    state.namaController.dispose();
    state.deskripsiController.dispose();
    super.onClose();
  }
}
