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
      _fetchProjectData();
    }

    state.nameController.addListener(_checkFormValid);
    ever(state.selectedAssigneeIndex, (_) => _checkFormValid());
    ever(state.selectedPriority, (_) => _checkFormValid());
    ever(state.startDate, (_) => _checkFormValid());
    ever(state.dueDate, (_) => _checkFormValid());
  }

  void _checkFormValid() {
    state.isFormValid.value =
        state.nameController.text.trim().isNotEmpty && state.isDueDateValid;
  }

  Future<void> _fetchProjectData() async {
    final doc = await _db.collection('projects').doc(projectId).get();
    final members = List<Map<String, dynamic>>.from(doc['members'] ?? []);

    final projStart =
        (doc['start_date'] as Timestamp?)?.toDate() ?? DateTime.now();
    final projEnd =
        (doc['end_date'] as Timestamp?)?.toDate() ??
        DateTime.now().add(const Duration(days: 30));

    state.projectStartDate.value = projStart;
    state.projectEndDate.value = projEnd;

    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    state.startDate.value = today.isBefore(projStart) ? projStart : today;
    state.dueDate.value = state.startDate.value;

    state.assignees.value = _mapMembers(members);
    _checkFormValid();
  }

  Future<void> _loadTaskForEdit() async {
    final projDoc = await _db.collection('projects').doc(projectId).get();
    final members = List<Map<String, dynamic>>.from(projDoc['members'] ?? []);

    state.projectStartDate.value =
        (projDoc['start_date'] as Timestamp?)?.toDate() ?? DateTime.now();
    state.projectEndDate.value =
        (projDoc['end_date'] as Timestamp?)?.toDate() ??
        DateTime.now().add(const Duration(days: 30));

    state.assignees.value = _mapMembers(members);

    final doc = await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(_taskId)
        .get();
    final data = doc.data()!;

    state.nameController.text = data['title'] ?? '';
    state.descController.text = data['description'] ?? '';

    final assigneeId = data['assignee_id'] ?? '';
    final assigneeIndex = state.assignees.indexWhere(
      (a) => a['uid'] == assigneeId,
    );
    state.selectedAssigneeIndex.value = assigneeIndex < 0 ? 0 : assigneeIndex;

    final priority = data['priority'] ?? 'tinggi';
    state.selectedPriority.value = state.priorities.indexWhere(
      (p) => (p['label'] as String).toLowerCase() == priority,
    );
    if (state.selectedPriority.value < 0) state.selectedPriority.value = 0;

    if (data['start_date'] != null) {
      state.startDate.value = (data['start_date'] as Timestamp).toDate();
    }
    if (data['due_date'] != null) {
      state.dueDate.value = (data['due_date'] as Timestamp).toDate();
    }

    _checkFormValid();
  }

  List<Map<String, dynamic>> _mapMembers(List<Map<String, dynamic>> members) {
    return members.map((m) {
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

  String formatDate(DateTime date) =>
      '${date.day} ${state.months[date.month - 1]} ${date.year}';

  void selectPriority(int index) => state.selectedPriority.value = index;

  void toggleAssigneeDropdown() => state.isAssigneeDropdownOpen.toggle();

  void selectAssignee(int index) {
    state.selectedAssigneeIndex.value = index;
    state.isAssigneeDropdownOpen.value = false;
  }

  Future<void> pickDate(BuildContext context, {required bool isStart}) async {
    final firstDate = state.projectStartDate.value;
    final lastDate = state.projectEndDate.value;
    final initial = isStart ? state.startDate.value : state.dueDate.value;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate)
          ? firstDate
          : initial.isAfter(lastDate)
          ? lastDate
          : initial,
      firstDate: firstDate,
      lastDate: lastDate,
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
      state.startDate.value = picked;
      if (state.dueDate.value.isBefore(picked)) {
        state.dueDate.value = picked;
      }
    } else {
      state.dueDate.value = picked;
    }
  }

  Future<void> handleSubmit({required bool isEdit}) async {
    if (!state.formKey.currentState!.validate()) return;
    if (!state.isDueDateValid) {
      AppSnackbar.error(
        'Tanggal tidak valid',
        'Tanggal selesai harus dalam rentang tanggal proyek',
      );
      return;
    }

    state.isLoading.value = true;
    try {
      final assignee = state.assignees[state.selectedAssigneeIndex.value];
      final priority = state.priorities[state.selectedPriority.value];
      final currentUid = FirebaseAuth.instance.currentUser!.uid;

      final data = {
        'title': state.nameController.text.trim(),
        'description': state.descController.text.trim(),
        'assignee_id': assignee['uid'],
        'assignee_name': assignee['name'],
        'priority': (priority['label'] as String).toLowerCase(),
        'start_date': Timestamp.fromDate(state.startDate.value),
        'due_date': Timestamp.fromDate(state.dueDate.value),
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
                'Kamu ditugaskan ke task: ${state.nameController.text.trim()}',
            'type': 'task_assigned',
            'project_id': projectId,
            'task_id': taskRef.id,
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

  String? validateName(String? val) {
    if (val == null || val.trim().isEmpty) {
      return 'Nama task tidak boleh kosong';
    }
    return null;
  }

  @override
  void onClose() {
    state.nameController.dispose();
    state.descController.dispose();
    super.onClose();
  }
}
