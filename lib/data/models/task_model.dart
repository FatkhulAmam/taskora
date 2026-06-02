import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

List<TaskModel> taskModelFromJson(String str) =>
    List<TaskModel>.from(json.decode(str).map((x) => TaskModel.fromJson(x)));

String taskModelToJson(List<TaskModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String assigneeName;
  final String assigneeId;
  final String assigneeInitials;
  final String status;
  final String priority;
  final DateTime? startDate;
  final DateTime? dueDate;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.assigneeName,
    required this.assigneeId,
    required this.assigneeInitials,
    required this.status,
    required this.priority,
    this.startDate,
    this.dueDate,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? assigneeName,
    String? assigneeId,
    String? assigneeInitials,
    String? status,
    String? priority,
    DateTime? startDate,
    DateTime? dueDate,
  }) => TaskModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    assigneeName: assigneeName ?? this.assigneeName,
    assigneeId: assigneeId ?? this.assigneeId,
    assigneeInitials: assigneeInitials ?? this.assigneeInitials,
    status: status ?? this.status,
    priority: priority ?? this.priority,
    startDate: startDate ?? this.startDate,
    dueDate: dueDate ?? this.dueDate,
  );

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: json["id"],
    title: json["title"],
    description: json["description"],
    assigneeName: json["assigneeName"],
    assigneeId: json["assigneeId"],
    assigneeInitials: json["assigneeInitials"],
    status: json["status"],
    priority: json["priority"],
    startDate: DateTime.parse(json["start_date"]),
    dueDate: DateTime.parse(json["due_date"]),
  );

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      assigneeName: data['assignee_name'] ?? '',
      assigneeId: data['assignee_id'] ?? '',
      assigneeInitials: _initials(data['assignee_name'] ?? ''),
      status: data['status'] ?? 'todo',
      priority: data['priority'] ?? 'rendah',
      startDate: data['start_date'] != null
          ? (data['start_date'] as Timestamp).toDate()
          : null,
      dueDate: data['due_date'] != null
          ? (data['due_date'] as Timestamp).toDate()
          : null,
    );
  }

  static String _initials(String name) {
    return name
        .trim()
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join()
        .toUpperCase();
  }

  Map<String, dynamic> toJson() => {
    "title": title,
    "description": description,
    "assigneeName": assigneeName,
    "assigneeId": assigneeId,
    "assigneeInitials": assigneeInitials,
    "status": status,
    "priority": priority,
    "startDate": startDate?.toIso8601String(),
    "deadline": dueDate?.toIso8601String(),
  };
}

class ProjectItem {
  final String name;
  final String risk;
  final int taskCount;
  final String? sprint;
  final String? colorKey;

  ProjectItem({
    required this.name,
    required this.risk,
    required this.taskCount,
    this.sprint,
    this.colorKey,
  });

  ProjectItem copyWith({
    String? name,
    String? risk,
    int? taskCount,
    String? sprint,
    String? colorKey,
  }) => ProjectItem(
    name: name ?? this.name,
    risk: risk ?? this.risk,
    taskCount: taskCount ?? this.taskCount,
    sprint: sprint ?? this.sprint,
    colorKey: colorKey ?? this.colorKey,
  );

  factory ProjectItem.fromJson(Map<String, dynamic> json) => ProjectItem(
    name: json["name"],
    risk: json["risk"],
    taskCount: json["taskCount"],
    sprint: json["sprint"],
    colorKey: json["colorKey"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "risk": risk,
    "taskCount": taskCount,
    "sprint": sprint,
    "colorKey": colorKey,
  };
}

class ActivityModel {
  final String? type;
  final String? authorName;
  final String authorInitials;
  final String content;
  final String? newStatus;
  final String date;

  ActivityModel({
    this.type,
    this.authorName,
    required this.authorInitials,
    required this.content,
    this.newStatus,
    required this.date,
  });

  ActivityModel copyWith({
    String? type,
    String? authorName,
    String? authorInitials,
    String? content,
    String? newStatus,
    String? date,
  }) => ActivityModel(
    type: type ?? this.type,
    authorName: authorName ?? this.authorName,
    authorInitials: authorInitials ?? this.authorInitials,
    content: content ?? this.content,
    newStatus: newStatus ?? this.newStatus,
    date: date ?? this.date,
  );

  factory ActivityModel.fromJson(Map<String, dynamic> json) => ActivityModel(
    type: json["type"],
    authorName: json["authorName"],
    authorInitials: json["authorInitials"],
    content: json["content"],
    newStatus: json["newStatus"],
    date: json["date"],
  );

  Map<String, dynamic> toJson() => {
    "type": type,
    "authorName": authorName,
    "authorInitials": authorInitials,
    "content": content,
    "newStatus": newStatus,
    "date": date,
  };
}
