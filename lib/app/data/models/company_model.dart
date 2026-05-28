import 'package:isar/isar.dart';
import 'project_model.dart';
import 'contact_model.dart';

part 'company_model.g.dart';

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

enum CompanyCategory {
  construction,
  engineering,
  interior,
}

enum LeadStatus {
  newLead,
  contacted,
  inNegotiation,
  closedWon,
  lost,
}

enum UserRole {
  admin,
  fieldRep,
}

// ---------------------------------------------------------------------------
// CompanyModel — Isar collection (local DB)
// ---------------------------------------------------------------------------

@collection
class CompanyModel {
  CompanyModel();

  Id id = Isar.autoIncrement;

  /// Supabase remote primary key; null until first cloud sync
  @Index(unique: true, replace: true)
  String? remoteId;

  @Index(caseSensitive: false)
  late String name;

  @Enumerated(EnumType.name)
  late CompanyCategory category;

  @Enumerated(EnumType.name)
  LeadStatus leadStatus = LeadStatus.newLead;

  String? phone;
  String? email;
  String? website;
  String? address;
  String? logoUrl;
  String? notes;

  double? latitude;
  double? longitude;

  /// Field rep who originally captured this company
  late String createdByUserId;

  /// Manager can re-assign to another rep
  String? assignedToUserId;

  late DateTime createdAt;
  late DateTime updatedAt;

  bool isSynced = false;
  bool isDeleted = false;

  // Relations (Isar back-links keep FK integrity on device)
  @Backlink(to: 'company')
  final projects = IsarLinks<ProjectModel>();

  @Backlink(to: 'company')
  final contacts = IsarLinks<ContactModel>();

  // ---------------------------------------------------------------------------
  // JSON serialisation (for Supabase / AI pipeline)
  // ---------------------------------------------------------------------------

  factory CompanyModel.fromJson(Map<String, dynamic> json) => CompanyModel()
    ..remoteId = json['id'] as String?
    ..name = json['name'] as String
    ..category = CompanyCategory.values.byName(json['category'] as String)
    ..leadStatus = LeadStatus.values.byName(json['lead_status'] as String? ?? 'newLead')
    ..phone = json['phone'] as String?
    ..email = json['email'] as String?
    ..website = json['website'] as String?
    ..address = json['address'] as String?
    ..logoUrl = json['logo_url'] as String?
    ..notes = json['notes'] as String?
    ..latitude = (json['latitude'] as num?)?.toDouble()
    ..longitude = (json['longitude'] as num?)?.toDouble()
    ..createdByUserId = json['created_by_user_id'] as String
    ..assignedToUserId = json['assigned_to_user_id'] as String?
    ..createdAt = DateTime.parse(json['created_at'] as String)
    ..updatedAt = DateTime.parse(json['updated_at'] as String)
    ..isSynced = true;

  Map<String, dynamic> toJson() => {
        if (remoteId != null) 'id': remoteId,
        'name': name,
        'category': category.name,
        'lead_status': leadStatus.name,
        'phone': phone,
        'email': email,
        'website': website,
        'address': address,
        'logo_url': logoUrl,
        'notes': notes,
        'latitude': latitude,
        'longitude': longitude,
        'created_by_user_id': createdByUserId,
        'assigned_to_user_id': assignedToUserId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  /// Creates a lightweight summary payload for the AI review screen
  factory CompanyModel.fromAiExtraction(Map<String, dynamic> ai) => CompanyModel()
    ..name = ai['company_name'] as String? ?? ''
    ..phone = ai['phone'] as String?
    ..email = ai['email'] as String?
    ..website = ai['website'] as String?
    ..category = _parseAiCategory(ai['category'] as String?)
    ..leadStatus = LeadStatus.newLead
    ..createdAt = DateTime.now()
    ..updatedAt = DateTime.now()
    ..createdByUserId = ''  // filled in by controller before persisting
    ..isSynced = false;

  static CompanyCategory _parseAiCategory(String? raw) {
    if (raw == null) return CompanyCategory.construction;
    final lower = raw.toLowerCase();
    if (lower.contains('engineer')) return CompanyCategory.engineering;
    if (lower.contains('interior')) return CompanyCategory.interior;
    return CompanyCategory.construction;
  }

  CompanyModel copyWith({
    String? name,
    CompanyCategory? category,
    LeadStatus? leadStatus,
    String? phone,
    String? email,
    String? website,
    String? address,
    String? notes,
    double? latitude,
    double? longitude,
    String? assignedToUserId,
  }) {
    final copy = CompanyModel()
      ..id = id
      ..remoteId = remoteId
      ..name = name ?? this.name
      ..category = category ?? this.category
      ..leadStatus = leadStatus ?? this.leadStatus
      ..phone = phone ?? this.phone
      ..email = email ?? this.email
      ..website = website ?? this.website
      ..address = address ?? this.address
      ..logoUrl = logoUrl
      ..notes = notes ?? this.notes
      ..latitude = latitude ?? this.latitude
      ..longitude = longitude ?? this.longitude
      ..createdByUserId = createdByUserId
      ..assignedToUserId = assignedToUserId ?? this.assignedToUserId
      ..createdAt = createdAt
      ..updatedAt = DateTime.now()
      ..isSynced = false
      ..isDeleted = isDeleted;
    return copy;
  }

  @override
  String toString() => 'CompanyModel(id: $id, name: $name, category: ${category.name})';
}
