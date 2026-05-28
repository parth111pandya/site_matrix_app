import 'package:isar/isar.dart';

part 'task_model.g.dart';

enum TaskPriority { low, medium, high }

enum TaskStatus { pending, done, cancelled }

@collection
class TaskModel {
  TaskModel();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? remoteId;

  @Index()
  late String companyRemoteId;

  String? projectRemoteId;

  late String title;
  String? description;

  @Enumerated(EnumType.name)
  TaskPriority priority = TaskPriority.medium;

  @Enumerated(EnumType.name)
  TaskStatus status = TaskStatus.pending;

  /// When the local notification fires
  DateTime? dueAt;

  /// flutter_local_notifications notification ID (int)
  int? notificationId;

  late String createdByUserId;
  late DateTime createdAt;
  late DateTime updatedAt;

  bool isSynced = false;

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel()
    ..remoteId = json['id'] as String?
    ..companyRemoteId = json['company_id'] as String
    ..projectRemoteId = json['project_id'] as String?
    ..title = json['title'] as String
    ..description = json['description'] as String?
    ..priority = TaskPriority.values.byName(json['priority'] as String? ?? 'medium')
    ..status = TaskStatus.values.byName(json['status'] as String? ?? 'pending')
    ..dueAt = json['due_at'] != null ? DateTime.parse(json['due_at'] as String) : null
    ..createdByUserId = json['created_by_user_id'] as String
    ..createdAt = DateTime.parse(json['created_at'] as String)
    ..updatedAt = DateTime.parse(json['updated_at'] as String)
    ..isSynced = true;

  Map<String, dynamic> toJson() => {
        if (remoteId != null) 'id': remoteId,
        'company_id': companyRemoteId,
        'project_id': projectRemoteId,
        'title': title,
        'description': description,
        'priority': priority.name,
        'status': status.name,
        'due_at': dueAt?.toIso8601String(),
        'created_by_user_id': createdByUserId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
