import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../themes/colors.dart';
import 'create_edit_project_state.dart';

class CreateEditProjectLogic extends GetxController {
  final CreateEditProjectState state = CreateEditProjectState();

  // ─── Init (untuk mode Edit) ─────────────────────────
  void initForEdit({
    required String nama,
    required String deskripsi,
    required String sprint,
    required DateTime mulai,
    required DateTime selesai,
    required int colorIndex,
  }) {
    state.namaController.text = nama;
    state.deskripsiController.text = deskripsi;
    state.sprintController.text = sprint;
    state.tanggalMulai.value = mulai;
    state.tanggalSelesai.value = selesai;
    state.selectedColorIndex.value = colorIndex;
  }

  // ─── Methods ────────────────────────────────────────
  String formatDate(DateTime date) {
    return '${date.day} ${state.months[date.month - 1]} ${date.year}';
  }

  void selectColor(int index) => state.selectedColorIndex.value = index;

  Future<void> pickDate(BuildContext context, {required bool isStart}) async {
    final initial = isStart ? state.tanggalMulai.value : state.tanggalSelesai.value;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: AppColors.textWhite,
            surface: AppColors.bgWhite,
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

  Future<void> handleSubmit({required bool isEdit}) async {
    if (!state.formKey.currentState!.validate()) return;

    state.isLoading.value = true;
    try {
      // TODO: Integrasi Firestore
      // final data = {
      //   'nama': namaController.text.trim(),
      //   'deskripsi': deskripsiController.text.trim(),
      //   'sprint': sprintController.text.trim(),
      //   'tanggalMulai': tanggalMulai.value,
      //   'tanggalSelesai': tanggalSelesai.value,
      //   'warna': selectedColorIndex.value,
      // };
      // if (isEdit) await projectRepo.update(data);
      // else await projectRepo.create(data);

      Get.back();
      Get.snackbar(
        isEdit ? 'Project Diperbarui' : 'Project Dibuat',
        isEdit
            ? 'Perubahan berhasil disimpan'
            : '${state.namaController.text} berhasil ditambahkan',
        backgroundColor: AppColors.primaryBg,
        colorText: AppColors.primaryDark,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );
    } catch (e) {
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

  // ─── Validator ──────────────────────────────────────
  String? validateNama(String? val) {
    if (val == null || val.trim().isEmpty) {
      return 'Nama project tidak boleh kosong';
    }
    return null;
  }

  @override
  void onClose() {
    state.namaController.dispose();
    state.deskripsiController.dispose();
    state.sprintController.dispose();
    super.onClose();
  }
}