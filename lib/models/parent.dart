class Parent {
  final String id;
  final String mobileNumber;
  final String? authUserId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  Parent({
    required this.id,
    required this.mobileNumber,
    this.authUserId,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  Parent copyWith({
    String? id,
    String? mobileNumber,
    String? authUserId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return Parent(
      id: id ?? this.id,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      authUserId: authUserId ?? this.authUserId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  factory Parent.fromMap(Map<String, dynamic> map) {
    return Parent(
      id: map['id'] as String,
      mobileNumber: map['mobile_number'] as String,
      authUserId: map['auth_user_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: map['is_deleted'] == 1 || map['is_deleted'] == true,
      isDirty: map['is_dirty'] == 1 || map['is_dirty'] == true,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'auth_user_id': authUserId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'auth_user_id': authUserId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
