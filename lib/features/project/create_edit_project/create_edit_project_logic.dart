import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/utils/app_snackbar.dart';
import '../../../themes/colors.dart';
import '../../../utils/app_dialog.dart';
import 'create_edit_project_state.dart';

class CreateEditProjectLogic extends GetxController {
  final CreateEditProjectState state = CreateEditProjectState();
  final _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  String _initialName = '';
  String _initialDescription = '';
  String _initialSprint = '';
  DateTime _initialStartDate = DateTime.now();
  DateTime _initialEndDate = DateTime.now();
  int _initialColorIndex = 0;
  String? _projectId;

  @override
  void onInit() {
    super.onInit();

    state.nameController.addListener(_checkForm);
    state.descriptionController.addListener(_checkForm);
    state.sprintController.addListener(_checkForm);

    ever(state.startDate, (_) {
      _checkForm();
      _checkChanges();
    });
    ever(state.endDate, (_) {
      _checkForm();
      _checkChanges();
    });
    ever(state.selectedColorIndex, (_) => _checkChanges());

    final args = Get.arguments;
    if (args != null && args['isEdit'] == true) {
      final project = args['project'];
      _initForEdit(
        name: project.name,
        description: project.description,
        sprint: project.sprintName,
        startDate: project.startDate ?? DateTime.now(),
        endDate: project.endDate ?? DateTime.now(),
        colorIndex: state.labelColors
            .indexWhere(
              (c) =>
                  '#${c.value.toRadixString(16).substring(2).toUpperCase()}' ==
                  project.labelColor,
            )
            .clamp(0, state.labelColors.length - 1),
        projectId: args['projectId'],
      );
    }

    _checkForm();
  }

  void _checkForm() {
    state.isFormValid.value =
        state.nameController.text.trim().isNotEmpty &&
        state.sprintController.text.trim().isNotEmpty &&
        state.isEndDateValid;
    _checkChanges();
  }

  void _checkChanges() {
    state.hasChanges.value =
        state.nameController.text.trim() != _initialName ||
        state.descriptionController.text.trim() != _initialDescription ||
        state.sprintController.text.trim() != _initialSprint ||
        state.startDate.value != _initialStartDate ||
        state.endDate.value != _initialEndDate ||
        state.selectedColorIndex.value != _initialColorIndex;
  }

  void _initForEdit({
    required String name,
    required String description,
    required String sprint,
    required DateTime startDate,
    required DateTime endDate,
    required int colorIndex,
    String? projectId,
  }) {
    state.nameController.text = name;
    state.descriptionController.text = description;
    state.sprintController.text = sprint;
    state.startDate.value = startDate;
    state.endDate.value = endDate;
    state.selectedColorIndex.value = colorIndex;
    _projectId = projectId;

    _initialName = name;
    _initialDescription = description;
    _initialSprint = sprint;
    _initialStartDate = startDate;
    _initialEndDate = endDate;
    _initialColorIndex = colorIndex;

    _checkForm();
  }

  String formatDate(DateTime date) =>
      '${date.day} ${state.months[date.month - 1]} ${date.year}';

  void selectColor(int index) => state.selectedColorIndex.value = index;

  Future<void> pickDate(BuildContext context, {required bool isStart}) async {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final initial = isStart ? state.startDate.value : state.endDate.value;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(today) ? today : initial,
      firstDate: today,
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
      state.startDate.value = picked;
      // Auto-fix: kalau start > end, geser end
      if (state.endDate.value.isBefore(picked)) {
        state.endDate.value = picked;
      }
    } else {
      state.endDate.value = picked;
    }
  }

  Future<void> handleSubmit({required bool isEdit}) async {
    if (!state.formKey.currentState!.validate()) return;
    if (!state.isEndDateValid) {
      AppSnackbar.error(
        'Tanggal tidak valid',
        'Tanggal selesai harus setelah tanggal mulai',
      );
      return;
    }

    state.isLoading.value = true;
    try {
      final userDoc = await _db.collection('users').doc(_uid).get();
      final userName = userDoc['name'] ?? 'User';
      final userRole = userDoc['role'] ?? 'pm';

      final selectedColor = state.labelColors[state.selectedColorIndex.value];
      final hexColor =
          '#${selectedColor.value.toRadixString(16).substring(2).toUpperCase()}';

      final data = {
        'name': state.nameController.text.trim(),
        'description': state.descriptionController.text.trim(),
        'sprint_name': state.sprintController.text.trim(),
        'label_color': hexColor,
        'start_date': Timestamp.fromDate(state.startDate.value),
        'end_date': Timestamp.fromDate(state.endDate.value),
        'status': 'active',
        'is_deleted': false,
      };

      if (isEdit && _projectId != null) {
        await _db.collection('projects').doc(_projectId).update(data);
      } else {
        await _db.collection('projects').add({
          ...data,
          'pm_id': _uid,
          'members': [
            {'uid': _uid, 'name': userName, 'role': userRole},
          ],
          'created_at': FieldValue.serverTimestamp(),
        });
      }

      Get.back();
      Get.snackbar(
        isEdit ? 'Project Diperbarui' : 'Project Dibuat',
        isEdit
            ? 'Perubahan berhasil disimpan'
            : '${state.nameController.text} berhasil ditambahkan',
        backgroundColor: AppColors.primaryBg,
        colorText: AppColors.primaryDark,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );
    } catch (e) {
      AppSnackbar.error('Gagal', 'Terjadi kesalahan: $e');
    } finally {
      state.isLoading.value = false;
    }
  }

  Future<bool> onWillPop(bool isEdit) async {
    if (isEdit && state.hasChanges.value) {
      await _showUnsavedDialog();
      return false;
    }
    return true;
  }

  Future<void> _showUnsavedDialog() async {
    await AppDialog.show(
      icon: Icons.edit_note_rounded,
      iconColor: AppColors.warning,
      iconBg: AppColors.warningBg,
      title: 'Simpan Perubahan?',
      message: 'Kamu memiliki perubahan yang belum disimpan.',
      cancelLabel: 'Buang',
      confirmLabel: 'Simpan',
      confirmColor: AppColors.primary,
      barrierDismissible: false,
      onCancel: () {
        Get.back();
        Get.back();
      },
      onConfirm: () async {
        Get.back();
        await handleSubmit(isEdit: true);
      },
    );
  }

  @override
  void onClose() {
    state.nameController.dispose();
    state.descriptionController.dispose();
    state.sprintController.dispose();
    super.onClose();
  }
}
