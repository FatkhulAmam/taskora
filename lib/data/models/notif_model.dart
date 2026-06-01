import 'package:cloud_firestore/cloud_firestore.dart';

enum NotifType { riskHigh, deadlineDekat, taskSelesai, komentarBaru }

class NotifModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String type;
  final String? projectId;
  final String? taskId;
  final bool isRead;
  final DateTime createdAt;

  NotifModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.projectId,
    this.taskId,
    required this.isRead,
    required this.createdAt,
  });

  factory NotifModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotifModel(
      id: doc.id,
      userId: data['user_id'] ?? '',
      title: data['title'] ?? '',
      message: data['message'] ?? '',
      type: data['type'] ?? '',
      projectId: data['project_id'],
      taskId: data['task_id'],
      isRead: data['is_read'] ?? false,
      createdAt: (data['created_at'] as Timestamp).toDate(),
    );
  }

  NotifModel copyWith({bool? isRead}) => NotifModel(
    id: id,
    userId: userId,
    title: title,
    message: message,
    type: type,
    projectId: projectId,
    taskId: taskId,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt,
  );
}
