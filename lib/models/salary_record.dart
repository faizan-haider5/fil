class SalaryRecord {
  final String id;
  final String teacherId;
  final String month;
  final int year;
  final double totalFeeCollection;
  final double academyShare; // 33%
  final double remainingPool; // 67%
  final double subjectShareAmount;
  final String status; // 'Paid', 'Pending'
  final DateTime generatedDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  SalaryRecord({
    required this.id,
    required this.teacherId,
    required this.month,
    required this.year,
    required this.totalFeeCollection,
    required this.academyShare,
    required this.remainingPool,
    required this.subjectShareAmount,
    required this.status,
    required this.generatedDate,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  SalaryRecord copyWith({
    String? id,
    String? teacherId,
    String? month,
    int? year,
    double? totalFeeCollection,
    double? academyShare,
    double? remainingPool,
    double? subjectShareAmount,
    String? status,
    DateTime? generatedDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return SalaryRecord(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      month: month ?? this.month,
      year: year ?? this.year,
      totalFeeCollection: totalFeeCollection ?? this.totalFeeCollection,
      academyShare: academyShare ?? this.academyShare,
      remainingPool: remainingPool ?? this.remainingPool,
      subjectShareAmount: subjectShareAmount ?? this.subjectShareAmount,
      status: status ?? this.status,
      generatedDate: generatedDate ?? this.generatedDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  factory SalaryRecord.fromMap(Map<String, dynamic> map) {
    return SalaryRecord(
      id: map['id'] as String,
      teacherId: map['teacher_id'] as String,
      month: map['month'] as String,
      year: map['year'] as int,
      totalFeeCollection: (map['total_fee_collection'] as num).toDouble(),
      academyShare: (map['academy_share'] as num).toDouble(),
      remainingPool: (map['remaining_pool'] as num).toDouble(),
      subjectShareAmount: (map['subject_share_amount'] as num).toDouble(),
      status: map['status'] as String,
      generatedDate: DateTime.parse(map['generated_date'] as String),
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
      'month': month,
      'year': year,
      'total_fee_collection': totalFeeCollection,
      'academy_share': academyShare,
      'remaining_pool': remainingPool,
      'subject_share_amount': subjectShareAmount,
      'status': status,
      'generated_date': generatedDate.toIso8601String(),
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
      'month': month,
      'year': year,
      'total_fee_collection': totalFeeCollection,
      'academy_share': academyShare,
      'remaining_pool': remainingPool,
      'subject_share_amount': subjectShareAmount,
      'status': status,
      'generated_date': generatedDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
