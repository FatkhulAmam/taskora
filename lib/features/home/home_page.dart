import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/features/home/widget/project_card_widget.dart';
import 'package:taskora/features/home/widget/risk_card_widget.dart';
import 'package:taskora/features/home/widget/stat_widget.dart';
import 'package:taskora/routes/app_routes.dart';
import 'package:taskora/themes/colors.dart';
import 'package:taskora/themes/style.dart';

import '../../utils/base_page.dart';
import 'home_logic.dart';

class HomePage extends BasePage<HomeLogic> {
  @override
  bool get safeArea => true;

  @override
  String get title => 'HOME';

  @override
  Widget buildBody(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: 20),
          _statSection(),
          const SizedBox(height: 20),
          const RiskCardWidget(),
          const SizedBox(height: 20),
          _projectHeader(),
          const SizedBox(height: 15),
          _buildProjectList(),
        ],
      ),
    );
  }

  Widget _header() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.greeting,
                  style: AppStyle.h3.copyWith(color: AppColors.textSecondary),
                ),
                SizedBox(height: 4),
                Obx(() {
                  return Text(
                    controller.state.user.value?.name ?? 'Taskora User',
                    style: AppStyle.h1.copyWith(color: AppColors.textBlack),
                  );
                }),
              ],
            ),
            Obx(() {
              final name = controller.state.user.value?.name ?? '';
              final initials = name.isNotEmpty
                  ? name.trim().split(' ').map((e) => e[0]).take(2).join()
                  : '?';
              return CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary,
                child: Text(
                  initials.toUpperCase(),
                  style: AppStyle.h1.copyWith(color: AppColors.textWhite),
                ),
              );
            }),
          ],
        ),
        SizedBox(height: 15),
        Row(
          children: [
            Expanded(child: Divider(color: AppColors.border, thickness: 1)),
            const SizedBox(width: 10),
            Obx(
              () => Text(
                controller.state.user.value?.role == 'pm'
                    ? 'Project Manager'
                    : controller.state.user.value?.role == 'developer'
                    ? 'Developer'
                    : 'Stakeholder',
                style: AppStyle.body.copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Divider(color: AppColors.border, thickness: 1)),
          ],
        ),
      ],
    );
  }

  Widget _statSection() {
    return Obx(
      () => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          StatCard(
            title: "Project Active",
            value: controller.state.activeProjects.toString(),
            color: AppColors.success,
          ),
          StatCard(
            title: "Task Pending",
            value: controller.state.totalPending.value.toString(),
            color: AppColors.warning,
          ),
          StatCard(
            title: "Task Overdue",
            value: controller.state.totalDueDate.value.toString(),
            color: AppColors.danger,
          ),
        ],
      ),
    );
  }

  Widget _projectHeader() {
    return Obx(() {
      final isPM = controller.state.user.value?.role == 'pm';
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'My Project',
            style: AppStyle.h2.copyWith(fontWeight: FontWeight.bold),
          ),
          if (isPM)
            GestureDetector(
              onTap: () => Get.toNamed(Routes.CE_PROJECT),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_box_outlined, color: AppColors.bgWhite),
                    SizedBox(width: 5),
                    Text(
                      'Buat Project',
                      style: AppStyle.body.copyWith(
                        color: AppColors.bgWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildProjectList() {
    return Obx(() {
      if (controller.state.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.state.projects.isEmpty) {
        return Center(
          child: Text(
            'Belum ada project',
            style: AppStyle.body.copyWith(color: AppColors.textSecondary),
          ),
        );
      }
      return Column(
        children: controller.state.projects.map((project) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10.0),
            child: ProjectCardWidget(
              onTap: () => Get.toNamed(
                Routes.DETAIL_PROJECT,
                arguments: {'projectId': project.id},
              ),
              title: project.name,
              status: project.status,
              progress: project.progress,
              risk: project.riskLevel,
              taskCount: project.taskCount,
              endDate: project.endDate,
            ),
          );
        }).toList(),
      );
    });
  }
}
