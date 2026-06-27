class TeacherSubjectAuthorization {
  final String id;
  final String teacherId;
  final String subject;
  final String grantedBy;
  final DateTime grantedAt;
  final DateTime? revokedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  TeacherSubjectAuthorization({
    required this.id,
    required this.teacherId,
    required this.subject,
    required this.grantedBy,
    required this.grantedAt,
    this.revokedAt,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  TeacherSubjectAuthorization copyWith({
    String? id,
    String? teacherId,
    String? subject,
    String? grantedBy,
    DateTime? grantedAt,
    DateTime? revokedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return TeacherSubjectAuthorization(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      subject: subject ?? this.subject,
      grantedBy: grantedBy ?? this.grantedBy,
      grantedAt: grantedAt ?? this.grantedAt,
      revokedAt: revokedAt ?? this.revokedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  factory TeacherSubjectAuthorization.fromMap(Map<String, dynamic> map) {
    return TeacherSubjectAuthorization(
      id: map['id'] as String,
      teacherId: map['teacher_id'] as String,
      subject: map['subject'] as String,
      grantedBy: map['granted_by'] as String,
      grantedAt: DateTime.parse(map['granted_at'] as String),
      revokedAt: map['revoked_at'] != null ? DateTime.parse(map['revoked_at'] as String) : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: map['is_deleted'] == 1 || map['is_deleted'] == true,
      isDirty: map['is_dirty'] == 1 || map['is_dirty'] == true,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'subject': subject,
      'granted_by': grantedBy,
      'granted_at': grantedAt.toIso8601String(),
      'revoked_at': revokedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'subject': subject,
      'granted_by': grantedBy,
      'granted_at': grantedAt.toIso8601String(),
      'revoked_at': revokedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
