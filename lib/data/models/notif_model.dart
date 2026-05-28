import 'dart:convert';

List<NotifModel> notifModelFromJson(String str) =>
    List<NotifModel>.from(json.decode(str).map((x) => NotifModel.fromJson(x)));

String notifModelToJson(List<NotifModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

enum NotifType { riskHigh, deadlineDekat, taskSelesai, komentarBaru }

class NotifModel {
  final String id;
  final NotifType type;
  final String title;
  final String subtitle;
  final String projectName;
  final String timeLabel;
  final bool isRead;
  final String? riskDetail;
  final String? commentText;
  final String? authorInitials;

  NotifModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.projectName,
    required this.timeLabel,
    required this.isRead,
    this.riskDetail,
    this.commentText,
    this.authorInitials,
  });

  NotifModel copyWith({
    String? id,
    NotifType? type,
    String? title,
    String? subtitle,
    String? projectName,
    String? timeLabel,
    bool? isRead,
    String? riskDetail,
    String? commentText,
    String? authorInitials,
  }) => NotifModel(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    projectName: projectName ?? this.projectName,
    timeLabel: timeLabel ?? this.timeLabel,
    isRead: isRead ?? this.isRead,
    riskDetail: riskDetail ?? this.riskDetail,
    commentText: commentText ?? this.commentText,
    authorInitials: authorInitials ?? this.authorInitials,
  );

  factory NotifModel.fromJson(Map<String, dynamic> json) => NotifModel(
    id: json["id"],
    type: json["type"],
    title: json["title"],
    subtitle: json["subtitle"],
    projectName: json["projectName"],
    timeLabel: json["timeLabel"],
    isRead: json["isRead"],
    riskDetail: json["riskDetail"],
    commentText: json["commentText"],
    authorInitials: json["authorInitials"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "title": title,
    "subtitle": subtitle,
    "projectName": projectName,
    "timeLabel": timeLabel,
    "isRead": isRead,
    "riskDetail": riskDetail,
    "commentText": commentText,
    "authorInitials": authorInitials,
  };
}
