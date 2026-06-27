class Student {
  final String id;
  final String rollNumber;
  final String name;
  final String fatherName;
  final int studentClass; // 9 or 10 (renamed from 'class' to avoid reserved keyword conflict)
  final String section; // 'Boys' or 'Girls'
  final String optionalGroup; // 'Biology' or 'Computer Science'
  final String parentMobile;
  final String feeCategory; // 'Regular', 'Concession', 'Free'
  final double? concessionAmount;
  final String? concessionReason;
  final String? freeReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  Student({
    required this.id,
    required this.rollNumber,
    required this.name,
    required this.fatherName,
    required this.studentClass,
    required this.section,
    required this.optionalGroup,
    required this.parentMobile,
    required this.feeCategory,
    this.concessionAmount,
    this.concessionReason,
    this.freeReason,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  Student copyWith({
    String? id,
    String? rollNumber,
    String? name,
    String? fatherName,
    int? studentClass,
    String? section,
    String? optionalGroup,
    String? parentMobile,
    String? feeCategory,
    double? concessionAmount,
    String? concessionReason,
    String? freeReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return Student(
      id: id ?? this.id,
      rollNumber: rollNumber ?? this.rollNumber,
      name: name ?? this.name,
      fatherName: fatherName ?? this.fatherName,
      studentClass: studentClass ?? this.studentClass,
      section: section ?? this.section,
      optionalGroup: optionalGroup ?? this.optionalGroup,
      parentMobile: parentMobile ?? this.parentMobile,
      feeCategory: feeCategory ?? this.feeCategory,
      concessionAmount: concessionAmount ?? this.concessionAmount,
      concessionReason: concessionReason ?? this.concessionReason,
      freeReason: freeReason ?? this.freeReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as String,
      rollNumber: map['roll_number'] as String,
      name: map['name'] as String,
      fatherName: map['father_name'] as String,
      studentClass: map['class'] as int,
      section: map['section'] as String,
      optionalGroup: map['optional_group'] as String,
      parentMobile: map['parent_mobile'] as String,
      feeCategory: map['fee_category'] as String,
      concessionAmount: map['concession_amount'] != null ? (map['concession_amount'] as num).toDouble() : null,
      concessionReason: map['concession_reason'] as String?,
      freeReason: map['free_reason'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: map['is_deleted'] == 1 || map['is_deleted'] == true,
      isDirty: map['is_dirty'] == 1 || map['is_dirty'] == true,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'roll_number': rollNumber,
      'name': name,
      'father_name': fatherName,
      'class': studentClass,
      'section': section,
      'optional_group': optionalGroup,
      'parent_mobile': parentMobile,
      'fee_category': feeCategory,
      'concession_amount': concessionAmount,
      'concession_reason': concessionReason,
      'free_reason': freeReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'roll_number': rollNumber,
      'name': name,
      'father_name': fatherName,
      'class': studentClass,
      'section': section,
      'optional_group': optionalGroup,
      'parent_mobile': parentMobile,
      'fee_category': feeCategory,
      'concession_amount': concessionAmount,
      'concession_reason': concessionReason,
      'free_reason': freeReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
