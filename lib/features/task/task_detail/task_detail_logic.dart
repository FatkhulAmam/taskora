import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:taskora/routes/app_routes.dart';

import '../../../data/models/task_model.dart';
import 'task_detail_state.dart';

class TaskDetailLogic extends GetxController {
  final TaskDetailState state = TaskDetailState();

  // ─── State ───────────────────────────────────────────
  final commentController = TextEditingController();
  final isSubmittingComment = false.obs;

  // ─── Dummy task data (nanti dari args/Firestore) ─────
  final task = TaskModel(
    id: '1',
    title: 'Integrasi API Profile',
    description:
    'Generate Lorem Ipsum placeholder text for use in your graphic, print and web layouts, and discover plugins for your favorite writing, design and blogging....',
    assigneeName: 'Fathul Amam',
    assigneeInitials: 'FA',
    status: 'inprogress',
    priority: 'tinggi',
    startDate: DateTime(2026, 8, 22),
    deadline: DateTime(2026, 8, 22), assigneeColor: '#000000',
  ).obs;

  // ─── Dummy activities ────────────────────────────────
  final activities = <ActivityModel>[
    ActivityModel(
      type: 'status_change',
      authorName: 'Fathul Amam',
      authorInitials: 'FA',
      content: 'mengubak status task ke',
      newStatus: 'In Progress',
      date: 'Hari ini - 09.02',
    ),
    ActivityModel(
      type: 'comment',
      authorName: 'Dominic Saint',
      authorInitials: 'DS',
      content: '"Pastikan error handler sudah di aplikasikan sesuai spesifikasi"',
      date: '12 agustus 2026 - 09.18',
    ),
  ].obs;

  // ─── Methods ─────────────────────────────────────────
  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> submitComment() async {
    if (commentController.text.trim().isEmpty) return;
    isSubmittingComment.value = true;

    // TODO: Kirim ke Firestore
    await Future.delayed(const Duration(milliseconds: 500));

    activities.add(ActivityModel(
      type: 'comment',
      authorName: 'Saya',
      authorInitials: 'SY',
      content: '"${commentController.text.trim()}"',
      date: 'Baru saja',
    ));

    commentController.clear();
    isSubmittingComment.value = false;
  }

  void goToEdit() {
    Get.toNamed(Routes.CE_TASK, arguments: {
      'isEdit': true,
    });
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }
}
