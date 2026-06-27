class Admin {
  final String id;
  final String username;
  final String mobileNumber;
  final String? authUserId;
  final String? profilePicture;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  Admin({
    required this.id,
    required this.username,
    required this.mobileNumber,
    this.authUserId,
    this.profilePicture,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  Admin copyWith({
    String? id,
    String? username,
    String? mobileNumber,
    String? authUserId,
    String? profilePicture,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return Admin(
      id: id ?? this.id,
      username: username ?? this.username,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      authUserId: authUserId ?? this.authUserId,
      profilePicture: profilePicture ?? this.profilePicture,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  // From database (SQLite or Supabase)
  factory Admin.fromMap(Map<String, dynamic> map) {
    return Admin(
      id: map['id'] as String,
      username: map['username'] as String,
      mobileNumber: map['mobile_number'] as String,
      authUserId: map['auth_user_id'] as String?,
      profilePicture: map['profile_picture'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: map['is_deleted'] == 1 || map['is_deleted'] == true,
      isDirty: map['is_dirty'] == 1 || map['is_dirty'] == true,
    );
  }

  // To map for local SQLite storage
  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'username': username,
      'mobile_number': mobileNumber,
      'auth_user_id': authUserId,
      'profile_picture': profilePicture,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
    };
  }

  // To JSON for Supabase upload
  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'username': username,
      'mobile_number': mobileNumber,
      'auth_user_id': authUserId,
      'profile_picture': profilePicture,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
