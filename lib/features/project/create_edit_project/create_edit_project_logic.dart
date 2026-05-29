import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../themes/colors.dart';
import 'create_edit_project_state.dart';

class CreateEditProjectLogic extends GetxController {
  final CreateEditProjectState state = CreateEditProjectState();
  final _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;
  String get _userName => FirebaseAuth.instance.currentUser?.displayName ?? '';

  String _initialNama = '';
  String _initialDeskripsi = '';
  String _initialSprint = '';
  DateTime _initialMulai = DateTime(2026, 8, 19);
  DateTime _initialSelesai = DateTime(2026, 8, 19);
  int _initialColorIndex = 0;

  @override
  void onInit() {
    super.onInit();

    // Listen perubahan text field
    state.namaController.addListener(_checkForm);
    state.deskripsiController.addListener(_checkForm);
    state.sprintController.addListener(_checkForm);

    // Listen perubahan date & color
    ever(state.tanggalMulai, (_) {
      _checkForm();
      _checkChanges();
    });
    ever(state.tanggalSelesai, (_) {
      _checkForm();
      _checkChanges();
    });
    ever(state.selectedColorIndex, (_) => _checkChanges());

    final args = Get.arguments;
    if (args != null && args['isEdit'] == true) {
      final project = args['project'];
      initForEdit(
        nama: project.name,
        deskripsi: project.description,
        sprint: project.sprintName,
        mulai: project.startDate ?? DateTime.now(),
        selesai: project.endDate ?? DateTime.now(),
        colorIndex: state.labelColors.indexWhere(
              (c) => '#${c.value.toRadixString(16).substring(2).toUpperCase()}' == project.labelColor,
        ).clamp(0, state.labelColors.length - 1),
        projectId: args['projectId'],
      );
    }

    _checkForm();
  }

  String? _projectId;

  void _checkForm() {
    state.isFormValid.value =
        state.namaController.text.trim().isNotEmpty &&
            state.sprintController.text.trim().isNotEmpty;
    _checkChanges();
  }

  void _checkChanges() {
    state.hasChanges.value =
        state.namaController.text.trim() != _initialNama ||
            state.deskripsiController.text.trim() != _initialDeskripsi ||
            state.sprintController.text.trim() != _initialSprint ||
            state.tanggalMulai.value != _initialMulai ||
            state.tanggalSelesai.value != _initialSelesai ||
            state.selectedColorIndex.value != _initialColorIndex;
  }

  void initForEdit({
    required String nama,
    required String deskripsi,
    required String sprint,
    required DateTime mulai,
    required DateTime selesai,
    required int colorIndex,
    String? projectId,
  }) {
    state.namaController.text = nama;
    state.deskripsiController.text = deskripsi;
    state.sprintController.text = sprint;
    state.tanggalMulai.value = mulai;
    state.tanggalSelesai.value = selesai;
    state.selectedColorIndex.value = colorIndex;
    _projectId = projectId;

    // Simpan nilai awal
    _initialNama = nama;
    _initialDeskripsi = deskripsi;
    _initialSprint = sprint;
    _initialMulai = mulai;
    _initialSelesai = selesai;
    _initialColorIndex = colorIndex;

    _checkForm();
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
      // Ambil nama user dari Firestore
      final userDoc = await _db.collection('users').doc(_uid).get();
      final userName = userDoc['name'] ?? 'User';
      final userRole = userDoc['role'] ?? 'pm';

      // Warna label
      final selectedColor = state.labelColors[state.selectedColorIndex.value];
      final hexColor = '#${selectedColor.value.toRadixString(16).substring(2).toUpperCase()}';

      final data = {
        'name'        : state.namaController.text.trim(),
        'description' : state.deskripsiController.text.trim(),
        'sprint_name' : state.sprintController.text.trim(),
        'label_color' : hexColor,
        'start_date'  : Timestamp.fromDate(state.tanggalMulai.value),
        'end_date'    : Timestamp.fromDate(state.tanggalSelesai.value),
        'status'      : 'active',
        'is_deleted'  : false,
      };

      if (isEdit && _projectId != null) {
        // ─── EDIT ───────────────────────────────────────
        await _db.collection('projects').doc(_projectId).update(data);
      } else {
        // ─── CREATE ─────────────────────────────────────
        await _db.collection('projects').add({
          ...data,
          'pm_id'     : _uid,
          'members'   : [
            {
              'uid' : _uid,
              'name': userName,
              'role': userRole,
            }
          ],
          'created_at': FieldValue.serverTimestamp(),
        });
      }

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
        'Terjadi kesalahan: $e',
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

  Future<bool> onWillPop(bool isEdit) async {
    if (isEdit && state.hasChanges.value) {
      await showUnsavedDialog();
      return false;
    }
    return true;
  }

  Future<void> showUnsavedDialog() async {
    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: AppColors.bgWhite,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.warning,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Simpan Perubahan?',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'Kamu memiliki perubahan yang belum disimpan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back();
                        Get.back();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text(
                        'Buang',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Get.back();
                        await handleSubmit(isEdit: true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Simpan',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textWhite,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}