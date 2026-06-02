import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:taskora/routes/app_routes.dart';
import '../../../data/models/task_model.dart';
import '../../../utils/app_snackbar.dart';
import '../../../utils/confirm_delete_dialog.dart';
import 'task_detail_state.dart';

class TaskDetailLogic extends GetxController {
  final TaskDetailState state = TaskDetailState();
  final _db = FirebaseFirestore.instance;

  final commentController = TextEditingController();
  final isSubmittingComment = false.obs;
  final isLoading = true.obs;

  late final String projectId;
  late final String taskId;

  final task = Rxn<TaskModel>();
  final activities = <ActivityModel>[].obs;

  String get _currentUid => FirebaseAuth.instance.currentUser!.uid;

  bool get isPM => state.projectPmId.value == _currentUid;

  bool get isAssignee => task.value?.assigneeId == _currentUid;

  bool get canChangeStatus => isPM || isAssignee;

  bool get canEditDelete => isPM;

  @override
  void onInit() {
    super.onInit();
    projectId = Get.arguments['projectId'];
    taskId = Get.arguments['taskId'];
    _fetchProjectPmId();
    listenTask();
    fetchComments();
  }

  Future<void> _fetchProjectPmId() async {
    final doc = await _db.collection('projects').doc(projectId).get();
    state.projectPmId.value = doc['pm_id'] ?? '';
  }

  void listenTask() {
    _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(taskId)
        .snapshots()
        .listen((doc) {
          if (doc.exists) {
            task.value = TaskModel.fromFirestore(doc);
          }
          isLoading.value = false;
        });
  }

  void fetchComments() {
    _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(taskId)
        .collection('comments')
        .orderBy('created_at', descending: false)
        .snapshots()
        .listen((snap) {
          activities.value = snap.docs.map((doc) {
            final data = doc.data();
            final type = data['type'] ?? 'comment';
            return ActivityModel(
              type: type,
              authorName: data['user_name'] ?? '',
              authorInitials: _getInitials(data['user_name'] ?? ''),
              content: data['message'] ?? '',
              newStatus: data['new_status'],
              date: _formatTimestamp(data['created_at']),
            );
          }).toList();
        });
  }

  Future<void> submitComment() async {
    if (commentController.text.trim().isEmpty) return;
    isSubmittingComment.value = true;

    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';

    final userDoc = await _db.collection('users').doc(uid).get();
    final userName = userDoc['name'] ?? 'User';

    await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(taskId)
        .collection('comments')
        .add({
          'user_id': uid,
          'user_name': userName,
          'avatar_url': null,
          'message': commentController.text.trim(),
          'created_at': FieldValue.serverTimestamp(),
        });

    commentController.clear();
    isSubmittingComment.value = false;
  }

  void goToEdit() {
    Get.toNamed(
      Routes.CE_TASK,
      arguments: {'isEdit': true, 'projectId': projectId, 'taskId': taskId},
    );
  }

  String formatDate(DateTime? date) {
    if (date == null) return '-';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getInitials(String name) {
    return name
        .trim()
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join()
        .toUpperCase();
  }

  String _formatTimestamp(dynamic ts) {
    if (ts == null) return 'Baru saja';
    final date = (ts as Timestamp).toDate();
    return '${date.day} ${_monthName(date.month)} ${date.year} - ${date.hour.toString().padLeft(2, '0')}.${date.minute.toString().padLeft(2, '0')}';
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return months[month - 1];
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }

  Future<void> updateStatus(String newStatus) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final userDoc = await _db.collection('users').doc(uid).get();
      final userName = userDoc['name'] ?? 'User';

      final statusLabels = {
        'todo': 'To Do',
        'in_progress': 'In Progress',
        'done': 'Done',
        'on_hold': 'On Hold',
      };

      await _db
          .collection('projects')
          .doc(projectId)
          .collection('tasks')
          .doc(taskId)
          .update({
            'status': newStatus,
            'completed_at': newStatus == 'done'
                ? FieldValue.serverTimestamp()
                : null,
          });

      await _db
          .collection('projects')
          .doc(projectId)
          .collection('tasks')
          .doc(taskId)
          .collection('comments')
          .add({
            'user_id': uid,
            'user_name': userName,
            'avatar_url': null,
            'message':
                'mengubah status task ke ${statusLabels[newStatus] ?? newStatus}',
            'type': 'status_change', // ← untuk bedain di UI
            'new_status': newStatus,
            'created_at': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      AppSnackbar.error('Gagal', 'Gagal mengubah status: $e');
    }
  }

  Future<void> deleteTask() async {
    try {
      await _db
          .collection('projects')
          .doc(projectId)
          .collection('tasks')
          .doc(taskId)
          .update({
            'is_deleted': true,
            'deleted_at': FieldValue.serverTimestamp(),
          });
      Get.until((route) => route.settings.name == Routes.TASK_LIST);
      AppSnackbar.success('Task Dihapus', 'Task berhasil dihapus');
    } catch (e) {
      AppSnackbar.error('Gagal', 'Gagal menghapus task: $e');
    }
  }

  void showDeleteTaskDialog() {
    ConfirmDeleteDialog.show(
      title: 'Hapus Task',
      message:
          'Task yang dihapus tidak akan muncul lagi. Yakin ingin menghapus?',
      onConfirm: deleteTask,
    );
  }
}
