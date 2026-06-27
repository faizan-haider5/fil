class Exam {
  final String id;
  final String examType; // 'Weekly', 'Monthly', 'Series'
  final String academicSession; // e.g. '2025-26'
  final String month;
  final int? weekNumber; // Nullable, only for Weekly
  final String examName; // e.g. 'Series Test - May'
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  Exam({
    required this.id,
    required this.examType,
    required this.academicSession,
    required this.month,
    this.weekNumber,
    required this.examName,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  Exam copyWith({
    String? id,
    String? examType,
    String? academicSession,
    String? month,
    int? weekNumber,
    String? examName,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return Exam(
      id: id ?? this.id,
      examType: examType ?? this.examType,
      academicSession: academicSession ?? this.academicSession,
      month: month ?? this.month,
      weekNumber: weekNumber ?? this.weekNumber,
      examName: examName ?? this.examName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  factory Exam.fromMap(Map<String, dynamic> map) {
    return Exam(
      id: map['id'] as String,
      examType: map['exam_type'] as String,
      academicSession: map['academic_session'] as String,
      month: map['month'] as String,
      weekNumber: map['week_number'] as int?,
      examName: map['exam_name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: map['is_deleted'] == 1 || map['is_deleted'] == true,
      isDirty: map['is_dirty'] == 1 || map['is_dirty'] == true,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'exam_type': examType,
      'academic_session': academicSession,
      'month': month,
      'week_number': weekNumber,
      'exam_name': examName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'exam_type': examType,
      'academic_session': academicSession,
      'month': month,
      'week_number': weekNumber,
      'exam_name': examName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
