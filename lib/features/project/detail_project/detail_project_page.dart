import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:taskora/routes/app_routes.dart';

import '../../../data/models/project_model.dart';
import '../../../themes/colors.dart';
import '../../../themes/style.dart';
import '../../../utils/app_snackbar.dart';
import '../../../utils/base_page.dart';
import '../../../utils/confirm_delete_dialog.dart';
import 'detail_project_logic.dart';

class DetailProjectPage extends BasePage<DetailProjectLogic> {
  const DetailProjectPage({Key? key}) : super(key: key);

  Widget _sliverAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Icon(Icons.arrow_back),
      ),
      title: Text("Project Detail", style: AppStyle.h1),
      actions: [
        Obx(() {
          if (!controller.isPM) return const SizedBox();
          return Row(
            children: [
              GestureDetector(
                onTap: () => Get.toNamed(
                  Routes.CE_PROJECT,
                  arguments: {
                    'isEdit': true,
                    'projectId': controller.projectId,
                    'project': controller.state.project.value,
                  },
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.bgWhite,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.mode_edit_outline_outlined,
                      size: 20,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => controller.showDeleteProjectDialog(),
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.dangerBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.danger.withOpacity(0.3),
                      ),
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
        }),
      ],
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.state.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryDark),
        );
      }
      return CustomScrollView(
        slivers: [
          _sliverAppBar(),
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProjectHeader(),
                  const SizedBox(height: 12),
                  _buildRiskCard(),
                  const SizedBox(height: 16),
                  _buildTaskList(),
                  const SizedBox(height: 16),
                  _buildMemberList(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  @override
  String get title => "Detail Project";

  Widget _buildProjectHeader() {
    return Obx(() {
      final project = controller.state.project.value;
      if (project == null) return const SizedBox();
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    project.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Text(
                    controller.statusLabel,
                    style: TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Progress keseluruhan',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${(controller.progress * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: controller.progress,
                backgroundColor: AppColors.greyLight,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 8,
              ),
            ),

            const SizedBox(height: 15),
            _buildStatsRow(project),
            const SizedBox(height: 10),
            Divider(color: AppColors.border, thickness: 1),
            const SizedBox(height: 10),
            _buildDescription(project.description),
          ],
        ),
      );
    });
  }

  Widget _buildStatsRow(ProjectModel project) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Task',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '${controller.state.tasks.length} Task',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.dangerBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.danger.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Deadline',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  project.endDate != null
                      ? DateFormat('dd MMM yyyy').format(project.endDate!)
                      : '-',
                  style: TextStyle(
                    color: Color(0xFFCC4444),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(String projectDesc) {
    final isLong = projectDesc.length > 120;
    final fullText = projectDesc;
    final shortText = isLong
        ? "${projectDesc.substring(0, 120)}..."
        : projectDesc;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Deskripsi',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Obx(() {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.state.showFullDescription.value
                        ? fullText
                        : shortText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                  if (isLong) ...[
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () =>
                          controller.state.showFullDescription.toggle(),
                      child: Text(
                        controller.state.showFullDescription.value
                            ? 'sembunyikan'
                            : 'lihat detail',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskCard() {
    return Obx(() {
      final pred = controller.state.prediction.value;
      if (pred == null) return const SizedBox();

      final cardColor = pred.delayRisk == 0
          ? AppColors.primaryBg
          : pred.delayRisk == 1
          ? AppColors.warningBg
          : AppColors.dangerBg;

      final borderColor = pred.delayRisk == 0
          ? AppColors.primary.withOpacity(0.3)
          : pred.delayRisk == 1
          ? AppColors.warning.withOpacity(0.3)
          : AppColors.danger.withOpacity(0.3);

      final textColor = pred.delayRisk == 0
          ? AppColors.primary
          : pred.delayRisk == 1
          ? const Color(0xFFB45309)
          : const Color(0xFFCC4444);

      final iconColor = pred.delayRisk == 0
          ? AppColors.primary
          : pred.delayRisk == 1
          ? AppColors.warning
          : AppColors.danger;

      final badgeColor = pred.delayRisk == 0
          ? AppColors.primary
          : pred.delayRisk == 1
          ? AppColors.warning
          : AppColors.danger;

      final riskLabel = pred.delayRisk == 0
          ? 'LOW'
          : pred.delayRisk == 1
          ? 'MEDIUM'
          : 'HIGH';

      final confidence = '${(pred.riskProbability * 100).toStringAsFixed(0)}%';

      final timeAgo = () {
        final diff = DateTime.now().difference(pred.predictedAt);
        if (diff.inMinutes < 1) return 'Baru saja';
        if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
        if (diff.inHours < 24) return '${diff.inHours} jam lalu';
        return '${diff.inDays} hari lalu';
      }();

      final factors = controller.state.factors.take(2).toList();

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: iconColor, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prediksi Risiko',
                        style: AppStyle.bodyMedium.copyWith(color: textColor),
                      ),
                      Text(
                        'Confidence $confidence · $timeAgo',
                        style: AppStyle.caption.copyWith(color: textColor),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    riskLabel,
                    style: AppStyle.caption.copyWith(
                      color: AppColors.textWhite,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),

            if (factors.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.bgWhite,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: factors.map((f) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '• ',
                            style: AppStyle.body.copyWith(color: iconColor),
                          ),
                          Expanded(
                            child: Text(
                              f.description,
                              style: AppStyle.caption.copyWith(
                                color: textColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],

            const SizedBox(height: 12),
            Divider(
              color: AppColors.danger.withOpacity(0.2),
              height: 1,
              indent: 25,
              endIndent: 25,
            ),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: () => Get.toNamed(
                  Routes.PREDIC,
                  arguments: {
                    'projectId': controller.projectId,
                    'projectName': controller.state.project.value?.name ?? '',
                  },
                ),
                child: Text(
                  'Lihat Detail →',
                  style: AppStyle.subText.copyWith(
                    color: iconColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTaskList() {
    return Obx(() {
      final tasks = controller.state.tasks.take(3).toList();
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Tugas',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Obx(() {
                  if (!controller.isPM) return const SizedBox();
                  return GestureDetector(
                    onTap: () => Get.toNamed(
                      Routes.CE_TASK,
                      arguments: {
                        'isEdit': false,
                        'projectId': controller.projectId,
                      },
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.add, color: AppColors.bgWhite, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Tambah',
                            style: TextStyle(
                              color: AppColors.bgWhite,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 10),
            if (tasks.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: const Center(
                  child: Column(
                    children: [
                      Text(
                        'Belum ada task',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              ...tasks.map((task) {
                final status = controller.state.statusData(task.status);
                // final isActive = task.status == 'in_progress';
                // final statusColor = isActive
                //     ? AppColors.primary
                //     : AppColors.grey;
                // final statusBg = isActive
                //     ? AppColors.primaryBg
                //     : AppColors.greyLight;
                return GestureDetector(
                  onTap: () => Get.toNamed(
                    Routes.TASK_DETAIL,
                    arguments: {
                      'projectId': controller.projectId,
                      'taskId': task.id,
                    },
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgWhite,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: status['bg'] as Color,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: status['color'] as Color,
                              ),
                            ),
                            child: Text(
                              status['label'] as String,
                              style: TextStyle(
                                color: status['color'] as Color,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 4),
              if (controller.state.tasks.length > 3)
                Center(
                  child: GestureDetector(
                    onTap: () => Get.toNamed(
                      Routes.TASK_LIST,
                      arguments: {'projectId': controller.projectId},
                    ),
                    child: Text(
                      'lihat ${controller.state.tasks.length} task +',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildMemberList() {
    return Obx(() {
      final members = controller.state.project.value?.members ?? [];
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Anggota Project',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Obx(() {
                  if (!controller.isPM) return const SizedBox();
                  return GestureDetector(
                    onTap: () => controller.showAddMemberSheet(),
                    child: const Text(
                      '+ tambah',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 8),
            Obx(() {
              if (!controller.isPM) return const SizedBox();
              return Center(
                child: const Text(
                  'Tekan lama untuk menghapus anggota',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            ...members.map((member) {
              final name = member['name'] ?? '';
              final role = member['role'] ?? '';
              final initials = name
                  .trim()
                  .split(' ')
                  .map((e) => e.isNotEmpty ? e[0] : '')
                  .take(2)
                  .join()
                  .toUpperCase();

              Color avatarColor;
              Color badgeBg;
              Color badgeText;
              String roleLabel;

              switch (role) {
                case 'pm':
                  avatarColor = AppColors.warning;
                  badgeBg = AppColors.warningBg;
                  badgeText = const Color(0xFFB45309);
                  roleLabel = 'PM';
                  break;
                case 'developer':
                  avatarColor = AppColors.info;
                  badgeBg = const Color(0xFFEFF6FF);
                  badgeText = AppColors.info;
                  roleLabel = 'DEV';
                  break;
                default:
                  avatarColor = AppColors.primary;
                  badgeBg = AppColors.primaryBg;
                  badgeText = AppColors.primaryDark;
                  roleLabel = 'SH';
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onLongPress: () {
                    final currentUid = FirebaseAuth.instance.currentUser!.uid;
                    if (member['uid'] == currentUid) {
                      AppSnackbar.warning(
                        'Info',
                        'Tidak bisa menghapus diri sendiri',
                      );
                      return;
                    }
                    if (member['role'] == 'pm') {
                      AppSnackbar.warning(
                        'Info',
                        'PM tidak bisa dihapus dari project',
                      );
                      return;
                    }
                    ConfirmDeleteDialog.show(
                      title: 'Hapus Anggota',
                      message:
                          '${member['name']} akan dihapus dari project ini.',
                      onConfirm: () {
                        Get.back();
                        controller.removeMember(member['uid']);
                      },
                    );
                  },
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: avatarColor.withOpacity(0.15),
                        child: Text(
                          initials,
                          style: TextStyle(
                            color: avatarColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          roleLabel,
                          style: TextStyle(
                            color: badgeText,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      );
    });
  }
}
