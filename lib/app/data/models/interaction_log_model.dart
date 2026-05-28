import 'package:isar/isar.dart';

part 'interaction_log_model.g.dart';

enum InteractionType {
  note,
  call,
  voiceMemo,
  siteVisit,
  email,
  meeting,
}

@collection
class InteractionLogModel {
  InteractionLogModel();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? remoteId;

  @Index()
  late String companyRemoteId;

  String? projectRemoteId;
  String? contactRemoteId;

  @Enumerated(EnumType.name)
  late InteractionType type;

  late String content;

  /// Local path to audio file (voice memo)
  String? audioPath;

  /// Duration in seconds for voice memos
  int? audioDurationSeconds;

  late String createdByUserId;
  late DateTime createdAt;

  bool isSynced = false;

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory InteractionLogModel.fromJson(Map<String, dynamic> json) =>
      InteractionLogModel()
        ..remoteId = json['id'] as String?
        ..companyRemoteId = json['company_id'] as String
        ..projectRemoteId = json['project_id'] as String?
        ..contactRemoteId = json['contact_id'] as String?
        ..type = InteractionType.values.byName(json['type'] as String)
        ..content = json['content'] as String
        ..audioPath = json['audio_path'] as String?
        ..audioDurationSeconds = json['audio_duration_seconds'] as int?
        ..createdByUserId = json['created_by_user_id'] as String
        ..createdAt = DateTime.parse(json['created_at'] as String)
        ..isSynced = true;

  Map<String, dynamic> toJson() => {
        if (remoteId != null) 'id': remoteId,
        'company_id': companyRemoteId,
        'project_id': projectRemoteId,
        'contact_id': contactRemoteId,
        'type': type.name,
        'content': content,
        'audio_path': audioPath,
        'audio_duration_seconds': audioDurationSeconds,
        'created_by_user_id': createdByUserId,
        'created_at': createdAt.toIso8601String(),
      };
}
