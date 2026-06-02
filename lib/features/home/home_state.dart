import 'package:get/get.dart';

import '../../data/models/project_model.dart';
import '../../data/models/user_model.dart';

class HomeState {
  final user = Rxn<UserModel>();
  final projects = <ProjectModel>[].obs;
  final isLoading = false.obs;
  final riskAlert = Rxn<RiskAlert>();
  final totalPending = 0.obs;
  final totalDueDate = 0.obs;

  int get activeProjects => projects.where((p) => p.status == 'active').length;
}

class RiskAlert {
  final String projectId;
  final String projectName;
  final int delayRisk;
  final double riskProbability;
  final String topFactor;
  final DateTime predictedAt;

  RiskAlert({
    required this.projectId,
    required this.projectName,
    required this.delayRisk,
    required this.riskProbability,
    required this.topFactor,
    required this.predictedAt,
  });

  String get riskLabel {
    if (delayRisk == 0) return 'LOW';
    if (delayRisk == 1) return 'MEDIUM';
    return 'HIGH';
  }
}
