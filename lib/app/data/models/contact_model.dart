import 'package:isar/isar.dart';
import 'company_model.dart';

part 'contact_model.g.dart';

enum ContactRole {
  siteEngineer,
  procurementHead,
  projectManager,
  architect,
  owner,
  other,
}

@collection
class ContactModel {
  ContactModel();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? remoteId;

  final company = IsarLink<CompanyModel>();

  @Index()
  late String companyRemoteId;

  @Index(caseSensitive: false)
  late String name;

  @Enumerated(EnumType.name)
  ContactRole role = ContactRole.other;

  String? phone;
  String? email;
  String? department;
  String? notes;
  String? avatarUrl;

  late String createdByUserId;
  late DateTime createdAt;
  late DateTime updatedAt;

  bool isSynced = false;
  bool isDeleted = false;

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory ContactModel.fromJson(Map<String, dynamic> json) => ContactModel()
    ..remoteId = json['id'] as String?
    ..companyRemoteId = json['company_id'] as String
    ..name = json['name'] as String
    ..role = ContactRole.values.byName(json['role'] as String? ?? 'other')
    ..phone = json['phone'] as String?
    ..email = json['email'] as String?
    ..department = json['department'] as String?
    ..notes = json['notes'] as String?
    ..avatarUrl = json['avatar_url'] as String?
    ..createdByUserId = json['created_by_user_id'] as String
    ..createdAt = DateTime.parse(json['created_at'] as String)
    ..updatedAt = DateTime.parse(json['updated_at'] as String)
    ..isSynced = true;

  Map<String, dynamic> toJson() => {
        if (remoteId != null) 'id': remoteId,
        'company_id': companyRemoteId,
        'name': name,
        'role': role.name,
        'phone': phone,
        'email': email,
        'department': department,
        'notes': notes,
        'avatar_url': avatarUrl,
        'created_by_user_id': createdByUserId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  ContactModel copyWith({
    String? name,
    ContactRole? role,
    String? phone,
    String? email,
    String? department,
    String? notes,
  }) {
    final copy = ContactModel()
      ..id = id
      ..remoteId = remoteId
      ..companyRemoteId = companyRemoteId
      ..name = name ?? this.name
      ..role = role ?? this.role
      ..phone = phone ?? this.phone
      ..email = email ?? this.email
      ..department = department ?? this.department
      ..notes = notes ?? this.notes
      ..avatarUrl = avatarUrl
      ..createdByUserId = createdByUserId
      ..createdAt = createdAt
      ..updatedAt = DateTime.now()
      ..isSynced = false
      ..isDeleted = isDeleted;
    return copy;
  }
}
