import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/task_model.dart';
import '../../../themes/colors.dart';
import '../../../themes/style.dart';
import '../../../utils/base_page.dart';
import 'task_detail_logic.dart';
import 'task_detail_state.dart';

class TaskDetailPage extends BasePage<TaskDetailLogic> {
  const TaskDetailPage({super.key});

  @override
  String get title => 'Task Detail';

  @override
  bool get resizeToAvoidBottomInset => true;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: AppColors.primaryDark),
          ),
        );
      }

      return CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Obx(
              () => Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTaskHeader(),
                    const SizedBox(height: 12),
                    _buildDescription(),
                    const SizedBox(height: 16),
                    _buildInfoSection(),
                    const SizedBox(height: 20),
                    _buildAktivitasSection(),
                    const SizedBox(height: 80), // space for bottom bar
                  ],
                ),
              ),
            ),
          ),

          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: _buildBottomBar(context),
            ),
          ),
        ],
      );
    });
  }

  // ─── AppBar ──────────────────────────────────────────
  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Icon(Icons.arrow_back),
      ),
      title: Text("Task Detail", style: AppStyle.h1),
      actions: [
        GestureDetector(
          onTap: () => controller.showDeleteTaskDialog(),
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.dangerBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger.withOpacity(0.3)),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: AppColors.danger,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Task Header ─────────────────────────────────────
  Widget _buildTaskHeader() {
    return Obx(() {
      final task = controller.task.value!;
      final statusData = _statusData(task.status);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              task.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: statusData['bg'] as Color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusData['color'] as Color),
            ),
            child: Text(
              statusData['label'] as String,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: statusData['color'] as Color,
              ),
            ),
          ),
        ],
      );
    });
  }

  // ─── Description ─────────────────────────────────────
  Widget _buildDescription() {
    return Obx(() {
      final task = controller.task.value;
      if (task == null) return const SizedBox();

      return Text(
        task.description,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
      );
    });
  }

  // ─── Info Section ────────────────────────────────────
  Widget _buildInfoSection() {
    return Obx(() {
      final task = controller.task.value;
      if (task == null) return const SizedBox();
      final priorityData = _priorityData(task.priority);

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            _buildInfoRow(
              label: 'Penugasan',
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      task.assigneeInitials,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    task.assigneeName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 20),
            _buildInfoRow(
              label: 'Status',
              child: GestureDetector(
                onTap: () => _showStatusSelector(task),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _statusData(task.status)['bg'] as Color,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _statusData(task.status)['color'] as Color,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _statusData(task.status)['label'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _statusData(task.status)['color'] as Color,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 14,
                        color: _statusData(task.status)['color'] as Color,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(color: AppColors.border, height: 20),
            _buildInfoRow(
              label: 'Prioritas',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: priorityData['color'] as Color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    priorityData['label'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: priorityData['color'] as Color,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 20),

            // Tanggal Mulai
            _buildInfoRow(
              label: 'Tanggal Mulai',
              child: Text(
                controller.formatDate(task.startDate),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Divider(color: AppColors.border, height: 20),

            // Deadline
            _buildInfoRow(
              label: 'Deadline',
              isDeadline: true,
              child: Text(
                controller.formatDate(task.dueDate),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoRow({
    required String label,
    required Widget child,
    bool isDeadline = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDeadline ? AppColors.danger : AppColors.textSecondary,
            fontWeight: isDeadline ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        child,
      ],
    );
  }

  // ─── Aktivitas ───────────────────────────────────────
  Widget _buildAktivitasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aktivitas',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...controller.activities.map(
          (a) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: a.type == 'status_change'
                ? _buildStatusChangeActivity(a)
                : _buildCommentActivity(a),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChangeActivity(ActivityModel a) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.primary,
          child: Text(
            a.authorInitials,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  children: [
                    TextSpan(
                      text: '${a.authorName} ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: '${a.content} '),
                    TextSpan(
                      text: a.newStatus ?? '',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                a.date,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommentActivity(ActivityModel a) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.info,
          child: Text(
            a.authorInitials,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${a.authorName} commented:',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgWhite,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.info, width: 1.5),
                ),
                child: Text(
                  a.content,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                a.date,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Bottom Bar ──────────────────────────────────────
  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Comment input
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary,
                child: Text(
                  'FA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller.commentController,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'tulis komentar...',
                    hintStyle: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 13,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    suffixIcon: Obx(
                      () => controller.isSubmittingComment.value
                          ? const Padding(
                              padding: EdgeInsets.all(10),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(
                                Icons.send_outlined,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              onPressed: controller.submitComment,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Edit Task Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: controller.goToEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Edit Task',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────
  Map<String, dynamic> _statusData(String status) {
    switch (status) {
      case 'todo':
        return {
          'label': 'To Do',
          'color': AppColors.info,
          'bg': const Color(0xFFEFF6FF),
        };
      case 'inprogress':
        return {
          'label': 'In Progress',
          'color': AppColors.warning,
          'bg': AppColors.warningBg,
        };
      case 'done':
        return {
          'label': 'Done',
          'color': AppColors.primary,
          'bg': AppColors.primaryBg,
        };
      default:
        return {
          'label': status,
          'color': AppColors.grey,
          'bg': AppColors.greyLight,
        };
    }
  }

  Map<String, dynamic> _priorityData(String priority) {
    switch (priority) {
      case 'tinggi':
        return {
          'label': 'Tinggi',
          'color': AppColors.danger,
          'bg': AppColors.dangerBg,
        };
      case 'sedang':
        return {
          'label': 'Sedang',
          'color': AppColors.warning,
          'bg': AppColors.warningBg,
        };
      case 'rendah':
        return {
          'label': 'Rendah',
          'color': AppColors.primary,
          'bg': AppColors.primaryBg,
        };
      default:
        return {
          'label': priority,
          'color': AppColors.grey,
          'bg': AppColors.greyLight,
        };
    }
  }

  void _showStatusSelector(TaskModel task) {
    final statuses = [
      {
        'key': 'todo',
        'label': 'To Do',
        'color': AppColors.info,
        'bg': const Color(0xFFEFF6FF),
      },
      {
        'key': 'in_progress',
        'label': 'In Progress',
        'color': AppColors.warning,
        'bg': AppColors.warningBg,
      },
      {
        'key': 'done',
        'label': 'Done',
        'color': AppColors.primary,
        'bg': AppColors.primaryBg,
      },
      {
        'key': 'on_hold',
        'label': 'On Hold',
        'color': AppColors.grey,
        'bg': AppColors.greyLight,
      },
    ];

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Ubah Status',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ...statuses.map((s) {
              final isCurrent = task.status == s['key'];
              return GestureDetector(
                onTap: () {
                  Get.back();
                  if (!isCurrent) {
                    controller.updateStatus(s['key'] as String);
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrent ? s['bg'] as Color : AppColors.bgWhite,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isCurrent ? s['color'] as Color : AppColors.border,
                      width: isCurrent ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: s['color'] as Color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s['label'] as String,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isCurrent
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isCurrent
                                ? s['color'] as Color
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isCurrent)
                        Icon(
                          Icons.check_circle,
                          color: s['color'] as Color,
                          size: 18,
                        ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
