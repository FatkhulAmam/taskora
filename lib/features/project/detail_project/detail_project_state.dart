import 'dart:ui';

import 'package:get/get.dart';

import '../../../data/models/prediction_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/task_model.dart';
import '../../../themes/colors.dart';

class DetailProjectState {
  final project = Rxn<ProjectModel>();
  final tasks = <TaskModel>[].obs;
  final prediction = Rxn<PredictionModel>();
  final isLoading = true.obs;
  final showFullDescription = false.obs;
  final factors = <RiskFactor>[].obs;
  final recommendations = <String>[].obs;

  Map<String, dynamic> statusData(String status) {
    switch (status) {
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
      case 'on_hold':
        return {
          'label': 'On Hold',
          'color': AppColors.grey,
          'bg': AppColors.greyLight,
        };
      default: // todo
        return {
          'label': 'To Do',
          'color': AppColors.info,
          'bg': const Color(0xFFEFF6FF),
        };
    }
  }
}
