import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectModel {
  final String id;
  final String name;
  final String description;
  final String sprintName;
  final String labelColor;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;
  final String pmId;
  final List<Map<String, dynamic>> members;
  final bool isDeleted;
  final DateTime createdAt;

  final int taskCount;
  final double progress;
  final String riskLevel;

  ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.sprintName,
    required this.labelColor,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.pmId,
    required this.members,
    required this.isDeleted,
    required this.createdAt,

    this.taskCount = 0,
    this.progress = 0.0,
    this.riskLevel = '-',
  });

  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProjectModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      sprintName: data['sprint_name'] ?? '',
      labelColor: data['label_color'] ?? '#2DD4A0',
      startDate: (data['start_date'] as Timestamp).toDate(),
      endDate: data['end_date'] != null
          ? (data['end_date'] as Timestamp).toDate()
          : null,
      status: data['status'] ?? 'active',
      pmId: data['pm_id'] ?? '',
      members: List<Map<String, dynamic>>.from(data['members'] ?? []),
      isDeleted: data['is_deleted'] ?? false,
      createdAt: (data['created_at'] as Timestamp).toDate(),
    );
  }
}