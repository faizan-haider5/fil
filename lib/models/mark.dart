class Mark {
  final String id;
  final String examId;
  final String studentId;
  final String subject;
  final double marksObtained;
  final double totalMarks;
  final String enteredBy; // teacher_id
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  Mark({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.subject,
    required this.marksObtained,
    required this.totalMarks,
    required this.enteredBy,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  Mark copyWith({
    String? id,
    String? examId,
    String? studentId,
    String? subject,
    double? marksObtained,
    double? totalMarks,
    String? enteredBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return Mark(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      studentId: studentId ?? this.studentId,
      subject: subject ?? this.subject,
      marksObtained: marksObtained ?? this.marksObtained,
      totalMarks: totalMarks ?? this.totalMarks,
      enteredBy: enteredBy ?? this.enteredBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  factory Mark.fromMap(Map<String, dynamic> map) {
    return Mark(
      id: map['id'] as String,
      examId: map['exam_id'] as String,
      studentId: map['student_id'] as String,
      subject: map['subject'] as String,
      marksObtained: (map['marks_obtained'] as num).toDouble(),
      totalMarks: (map['total_marks'] as num).toDouble(),
      enteredBy: map['entered_by'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: map['is_deleted'] == 1 || map['is_deleted'] == true,
      isDirty: map['is_dirty'] == 1 || map['is_dirty'] == true,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'exam_id': examId,
      'student_id': studentId,
      'subject': subject,
      'marks_obtained': marksObtained,
      'total_marks': totalMarks,
      'entered_by': enteredBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'exam_id': examId,
      'student_id': studentId,
      'subject': subject,
      'marks_obtained': marksObtained,
      'total_marks': totalMarks,
      'entered_by': enteredBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
