import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/utils/app_snackbar.dart';

import '../../../themes/colors.dart';
import 'create_edit_task_state.dart';

class CreateEditTaskLogic extends GetxController {
  final CreateEditTaskState state = CreateEditTaskState();
  final _db = FirebaseFirestore.instance;

  late final String projectId;
  String? _taskId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    projectId = args['projectId'];
    state.isEdit.value = args['isEdit'] ?? false;

    if (state.isEdit.value) {
      _taskId = args['taskId'];
      _loadTaskForEdit();
    } else {
      _fetchProjectMembers();
    }

    state.namaController.addListener(_checkFormValid);
    ever(state.selectedAssigneeIndex, (_) => _checkFormValid());
    ever(state.selectedPriority, (_) => _checkFormValid());
    ever(state.tanggalMulai, (_) => _checkFormValid());
    ever(state.tanggalSelesai, (_) => _checkFormValid());
  }

  void _checkFormValid() {
    state.isFormValid.value = state.namaController.text.trim().isNotEmpty;
  }

  Future<void> _fetchProjectMembers() async {
    final doc = await _db.collection('projects').doc(projectId).get();
    final members = List<Map<String, dynamic>>.from(doc['members'] ?? []);

    state.assignees.value = members.map((m) {
      final name = m['name'] ?? '';
      final initials = name
          .trim()
          .split(' ')
          .map((e) => e.isNotEmpty ? e[0] : '')
          .take(2)
          .join()
          .toUpperCase();
      return {
        'uid': m['uid'] ?? '',
        'name': name,
        'initials': initials,
        'role': m['role'] ?? '',
      };
    }).toList();
  }

  Future<void> _loadTaskForEdit() async {
    await _fetchProjectMembers();

    final doc = await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(_taskId)
        .get();

    final data = doc.data()!;
    state.namaController.text = data['title'] ?? '';
    state.deskripsiController.text = data['description'] ?? '';

    final assigneeId = data['assignee_id'] ?? '';
    final assigneeIndex = state.assignees.indexWhere(
      (a) => a['uid'] == assigneeId,
    );
    state.selectedAssigneeIndex.value = assigneeIndex < 0 ? 0 : assigneeIndex;

    final priority = data['priority'] ?? 'tinggi';
    state.selectedPriority.value = state.priorities.indexWhere(
      (p) => (p['label'] as String).toLowerCase() == priority,
    );

    if (data['start_date'] != null) {
      state.tanggalMulai.value = (data['start_date'] as Timestamp).toDate();
    }
    if (data['due_date'] != null) {
      state.tanggalSelesai.value = (data['due_date'] as Timestamp).toDate();
    }
  }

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

  Future<void> handleSubmit({required bool isEdit}) async {
    if (!state.formKey.currentState!.validate()) return;
    state.isLoading.value = true;

    try {
      final assignee = state.assignees[state.selectedAssigneeIndex.value];
      final priority = state.priorities[state.selectedPriority.value];
      final currentUid = FirebaseAuth.instance.currentUser!.uid;

      final data = {
        'title': state.namaController.text.trim(),
        'description': state.deskripsiController.text.trim(),
        'assignee_id': assignee['uid'],
        'assignee_name': assignee['name'],
        'priority': (priority['label'] as String).toLowerCase(),
        'start_date': Timestamp.fromDate(state.tanggalMulai.value),
        'due_date': Timestamp.fromDate(state.tanggalSelesai.value),
        'is_deleted': false,
      };

      if (isEdit && _taskId != null) {
        await _db
            .collection('projects')
            .doc(projectId)
            .collection('tasks')
            .doc(_taskId)
            .update(data);
      } else {
        final taskRef = await _db
            .collection('projects')
            .doc(projectId)
            .collection('tasks')
            .add({
              ...data,
              'status': 'todo',
              'completed_at': null,
              'created_at': FieldValue.serverTimestamp(),
            });

        if (assignee['uid'] != currentUid) {
          await _db.collection('notifications').add({
            'user_id': assignee['uid'],
            'title': 'Task Baru Ditugaskan',
            'message':
                'Kamu ditugaskan ke task: ${state.namaController.text.trim()}',
            'type': 'task_assigned',
            'project_id': projectId,
            'task_id': taskRef.id, // ← ID task yang baru dibuat
            'is_read': false,
            'created_at': FieldValue.serverTimestamp(),
          });
        }
      }

      Get.back();
      AppSnackbar.success(
        isEdit ? 'Task Diperbarui' : 'Task Dibuat',
        isEdit
            ? 'Perubahan berhasil disimpan'
            : 'Task baru berhasil ditambahkan',
      );
    } catch (e) {
      AppSnackbar.error('Gagal', 'Terjadi kesalahan: $e');
    } finally {
      state.isLoading.value = false;
    }
  }

  String? validateNama(String? val) {
    if (val == null || val.trim().isEmpty) {
      return 'Nama task tidak boleh kosong';
    }
    return null;
  }

  @override
  void onClose() {
    state.namaController.dispose();
    state.deskripsiController.dispose();
    super.onClose();
  }
}
