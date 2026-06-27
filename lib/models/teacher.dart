class Teacher {
  final String id;
  final String name;
  final String mobileNumber;
  final String? authUserId;
  final String assignedSubject;
  final String? profilePicture;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  Teacher({
    required this.id,
    required this.name,
    required this.mobileNumber,
    this.authUserId,
    required this.assignedSubject,
    this.profilePicture,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  Teacher copyWith({
    String? id,
    String? name,
    String? mobileNumber,
    String? authUserId,
    String? assignedSubject,
    String? profilePicture,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return Teacher(
      id: id ?? this.id,
      name: name ?? this.name,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      authUserId: authUserId ?? this.authUserId,
      assignedSubject: assignedSubject ?? this.assignedSubject,
      profilePicture: profilePicture ?? this.profilePicture,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  factory Teacher.fromMap(Map<String, dynamic> map) {
    return Teacher(
      id: map['id'] as String,
      name: map['name'] as String,
      mobileNumber: map['mobile_number'] as String,
      authUserId: map['auth_user_id'] as String?,
      assignedSubject: map['assigned_subject'] as String,
      profilePicture: map['profile_picture'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: map['is_deleted'] == 1 || map['is_deleted'] == true,
      isDirty: map['is_dirty'] == 1 || map['is_dirty'] == true,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'name': name,
      'mobile_number': mobileNumber,
      'auth_user_id': authUserId,
      'assigned_subject': assignedSubject,
      'profile_picture': profilePicture,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'name': name,
      'mobile_number': mobileNumber,
      'auth_user_id': authUserId,
      'assigned_subject': assignedSubject,
      'profile_picture': profilePicture,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
