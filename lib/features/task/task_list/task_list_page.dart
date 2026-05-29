import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/task_model.dart';
import '../../../themes/colors.dart';
import '../../../themes/style.dart';
import '../../../utils/base_page.dart';
import 'task_list_logic.dart';

class TaskListPage extends BasePage<TaskListLogic> {
  const TaskListPage({super.key});

  @override
  String get title => 'Task';

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.state.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.state.projects.isEmpty) {
        return const Center(
          child: Text(
            'Belum ada project',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        );
      }
      return CustomScrollView(
        slivers: [
          _buildHeader(),
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => _buildProjectDropdown()),
                  const SizedBox(height: 16),
                  Obx(() => _buildFilterGrid()),
                  const SizedBox(height: 16),
                  Obx(() => _buildTaskList()),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  // ─── Header ──────────────────────────────────────────
  Widget _buildHeader() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Icon(Icons.arrow_back),
      ),
      title: Text("Daftar Task", style: AppStyle.h1),
      actions: [
        GestureDetector(
          onTap: () => controller.goToCreate(),
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.bgWhite,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.add_box_outlined,
                    size: 20,
                    color: AppColors.primaryDark,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Tambah Task',
                    style: AppStyle.body.copyWith(color: AppColors.primaryDark),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Project Dropdown ────────────────────────────────
  Widget _buildProjectDropdown() {
    final isOpen = controller.state.isDropdownOpen.value;
    final current = controller.currentProject;
    if (current == null) return const SizedBox();

    return Column(
      children: [
        // Selector
        GestureDetector(
          onTap: controller.toggleDropdown,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.folder_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    current.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),

        // Dropdown items
        if (isOpen)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: List.generate(controller.state.projects.length, (i) {
                final p = controller.state.projects[i];
                final color = Color(
                  int.parse('FF${p.labelColor.replaceAll('#', '')}', radix: 16),
                );
                final isSelected =
                    controller.state.selectedProjectIndex.value == i;

                return GestureDetector(
                  onTap: () => controller.selectProject(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryBg
                          : Colors.transparent,
                      borderRadius: i == 0
                          ? const BorderRadius.vertical(
                        top: Radius.circular(10),
                      )
                          : i == controller.state.projects.length - 1
                          ? const BorderRadius.vertical(
                        bottom: Radius.circular(10),
                      )
                          : BorderRadius.zero,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.folder_outlined,
                            color: color,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: AppColors.danger,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Sprint: ${p.sprintName} · ${p.status}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  // ─── Filter Grid ─────────────────────────────────────
  Widget _buildFilterGrid() {
    final filters = [
      {'label': 'Semua', 'count': controller.totalCount},
      {'label': 'To Do', 'count': controller.todoCount},
      {'label': 'InProgress', 'count': controller.inProgressCount},
      {'label': 'Selesai', 'count': controller.doneCount},
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 4,
      children: List.generate(filters.length, (i) {
        final isSelected = controller.state.selectedFilter.value == i;
        return GestureDetector(
          onTap: () => controller.selectFilter(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.bgWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  filters[i]['label'] as String,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.textWhite
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withOpacity(0.25)
                        : AppColors.primaryBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${filters[i]['count']}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.textWhite
                          : AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ─── Task List ───────────────────────────────────────
  Widget _buildTaskList() {
    final tasks = controller.filteredTasks;
    if (tasks.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Tidak ada task',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: tasks
          .map(
            (task) =>
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildTaskCard(task),
            ),
      )
          .toList(),
    );
  }

  Widget _buildTaskCard(TaskModel task) {
    final statusData = _statusData(task.status);
    final priorityData = _priorityData(task.priority);

    return GestureDetector(
      onTap: () => controller.goToDetail(task),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusData['bg'] as Color,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusData['color'] as Color),
                  ),
                  child: Text(
                    statusData['label'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusData['color'] as Color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Assignee + Priority + Date
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    task.assigneeInitials,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textWhite,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    task.assigneeName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

                // Priority Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: priorityData['bg'] as Color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    priorityData['label'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: priorityData['color'] as Color,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Date
                Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 3),
                Text(
                  '${task.dueDate!.day.toString().padLeft(2, '0')}/${task
                      .dueDate!.month.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────
  Color _projectColor(String key) {
    switch (key) {
      case 'warning':
        return AppColors.warning;
      case 'danger':
        return AppColors.danger;
      case 'info':
        return AppColors.info;
      default:
        return AppColors.primary;
    }
  }

  Map<String, dynamic> _statusData(String status) {
    switch (status) {
      case 'todo':
        return {
          'label': 'To Do',
          'color': AppColors.info,
          'bg': const Color(0xFFEFF6FF),
        };
      case 'in_progress':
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
}
