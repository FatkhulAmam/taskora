import 'package:cloud_firestore/cloud_firestore.dart';

class PredictionModel {
  final String id;
  final String projectId;
  final String assessmentId;
  final int delayRisk;
  final double riskProbability;
  final DateTime predictedAt;

  final AssessmentData? assessment;

  PredictionModel({
    required this.id,
    required this.projectId,
    required this.assessmentId,
    required this.delayRisk,
    required this.riskProbability,
    required this.predictedAt,
    this.assessment,
  });

  String get riskLevel {
    switch (delayRisk) {
      case 0:
        return 'rendah';
      case 1:
        return 'sedang';
      case 2:
        return 'tinggi';
      default:
        return 'rendah';
    }
  }

  factory PredictionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PredictionModel(
      id: doc.id,
      projectId: data['project_id'] ?? '',
      assessmentId: data['assessment_id'] ?? '',
      delayRisk: data['delay_risk'] ?? 0,
      riskProbability: (data['risk_probability'] ?? 0.0).toDouble(),
      predictedAt: (data['predicted_at'] as Timestamp).toDate(),
    );
  }
}

class AssessmentData {
  final double totalTasks;
  final double completionRate;
  final double overdueRate;
  final double inProgressRate;
  final double taskNotStartedRate;
  final double daysRemaining;
  final double projectDurationDays;
  final double teamSize;
  final double avgTaskDurationDays;
  final double timeElapsedRatio;
  final double progressGap;

  AssessmentData({
    required this.totalTasks,
    required this.completionRate,
    required this.overdueRate,
    required this.inProgressRate,
    required this.taskNotStartedRate,
    required this.daysRemaining,
    required this.projectDurationDays,
    required this.teamSize,
    required this.avgTaskDurationDays,
    required this.timeElapsedRatio,
    required this.progressGap,
  });

  factory AssessmentData.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return AssessmentData(
      totalTasks: (d['total_tasks'] ?? 0).toDouble(),
      completionRate: (d['completion_rate'] ?? 0).toDouble(),
      overdueRate: (d['overdue_rate'] ?? 0).toDouble(),
      inProgressRate: (d['in_progress_rate'] ?? 0).toDouble(),
      taskNotStartedRate: (d['task_not_started_rate'] ?? 0).toDouble(),
      daysRemaining: (d['days_remaining'] ?? 0).toDouble(),
      projectDurationDays: (d['project_duration_days'] ?? 0).toDouble(),
      teamSize: (d['team_size'] ?? 0).toDouble(),
      avgTaskDurationDays: (d['avg_task_duration_days'] ?? 0).toDouble(),
      timeElapsedRatio: (d['time_elapsed_ratio'] ?? 0).toDouble(),
      progressGap: (d['progress_gap'] ?? 0).toDouble(),
    );
  }
}

class RiskFactor {
  final String description;
  final String level;

  RiskFactor({required this.description, required this.level});
}
