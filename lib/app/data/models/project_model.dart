import 'package:isar/isar.dart';
import 'company_model.dart';

part 'project_model.g.dart';

enum ProjectStatus {
  active,
  completed,
  onHold,
  cancelled,
}

@collection
class ProjectModel {
  ProjectModel();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? remoteId;

  /// FK to CompanyModel
  final company = IsarLink<CompanyModel>();

  // Convenience denormalised field so queries can filter without loading link
  @Index()
  late String companyRemoteId;

  @Index(caseSensitive: false)
  late String name;

  String? description;
  String? address;

  /// Billboard / site board photo stored locally or uploaded to cloud storage
  String? imagePath;
  String? imageUrl;

  late double latitude;
  late double longitude;

  @Enumerated(EnumType.name)
  ProjectStatus status = ProjectStatus.active;

  /// Marks this project for geofencing alerts
  bool isHighValue = false;

  late String createdByUserId;
  late DateTime createdAt;
  late DateTime updatedAt;

  bool isSynced = false;
  bool isDeleted = false;

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel()
    ..remoteId = json['id'] as String?
    ..companyRemoteId = json['company_id'] as String
    ..name = json['name'] as String
    ..description = json['description'] as String?
    ..address = json['address'] as String?
    ..imageUrl = json['image_url'] as String?
    ..latitude = (json['latitude'] as num).toDouble()
    ..longitude = (json['longitude'] as num).toDouble()
    ..status = ProjectStatus.values.byName(json['status'] as String? ?? 'active')
    ..isHighValue = json['is_high_value'] as bool? ?? false
    ..createdByUserId = json['created_by_user_id'] as String
    ..createdAt = DateTime.parse(json['created_at'] as String)
    ..updatedAt = DateTime.parse(json['updated_at'] as String)
    ..isSynced = true;

  Map<String, dynamic> toJson() => {
        if (remoteId != null) 'id': remoteId,
        'company_id': companyRemoteId,
        'name': name,
        'description': description,
        'address': address,
        'image_url': imageUrl,
        'latitude': latitude,
        'longitude': longitude,
        'status': status.name,
        'is_high_value': isHighValue,
        'created_by_user_id': createdByUserId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory ProjectModel.fromAiExtraction({
    required Map<String, dynamic> ai,
    required double latitude,
    required double longitude,
    String? imagePath,
  }) =>
      ProjectModel()
        ..name = ai['project_name'] as String? ?? 'Unnamed Project'
        ..description = ai['description'] as String?
        ..address = ai['address'] as String?
        ..latitude = latitude
        ..longitude = longitude
        ..imagePath = imagePath
        ..status = ProjectStatus.active
        ..companyRemoteId = ''
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now()
        ..createdByUserId = ''
        ..isSynced = false;

  ProjectModel copyWith({
    String? name,
    String? description,
    String? address,
    ProjectStatus? status,
    bool? isHighValue,
  }) {
    final copy = ProjectModel()
      ..id = id
      ..remoteId = remoteId
      ..companyRemoteId = companyRemoteId
      ..name = name ?? this.name
      ..description = description ?? this.description
      ..address = address ?? this.address
      ..imagePath = imagePath
      ..imageUrl = imageUrl
      ..latitude = latitude
      ..longitude = longitude
      ..status = status ?? this.status
      ..isHighValue = isHighValue ?? this.isHighValue
      ..createdByUserId = createdByUserId
      ..createdAt = createdAt
      ..updatedAt = DateTime.now()
      ..isSynced = false
      ..isDeleted = isDeleted;
    return copy;
  }
}
