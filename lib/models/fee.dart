class Fee {
  final String id;
  final String studentId;
  final String month; // e.g. 'January', 'February'
  final int year;
  final double amountDue;
  final double amountPaid;
  final String status; // 'Paid', 'Unpaid', 'Partial'
  final DateTime? paymentDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isDirty;

  Fee({
    required this.id,
    required this.studentId,
    required this.month,
    required this.year,
    required this.amountDue,
    required this.amountPaid,
    required this.status,
    this.paymentDate,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.isDirty = false,
  });

  Fee copyWith({
    String? id,
    String? studentId,
    String? month,
    int? year,
    double? amountDue,
    double? amountPaid,
    String? status,
    DateTime? paymentDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isDirty,
  }) {
    return Fee(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      month: month ?? this.month,
      year: year ?? this.year,
      amountDue: amountDue ?? this.amountDue,
      amountPaid: amountPaid ?? this.amountPaid,
      status: status ?? this.status,
      paymentDate: paymentDate ?? this.paymentDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isDirty: isDirty ?? this.isDirty,
    );
  }

  factory Fee.fromMap(Map<String, dynamic> map) {
    return Fee(
      id: map['id'] as String,
      studentId: map['student_id'] as String,
      month: map['month'] as String,
      year: map['year'] as int,
      amountDue: (map['amount_due'] as num).toDouble(),
      amountPaid: (map['amount_paid'] as num).toDouble(),
      status: map['status'] as String,
      paymentDate: map['payment_date'] != null ? DateTime.parse(map['payment_date'] as String) : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isDeleted: map['is_deleted'] == 1 || map['is_deleted'] == true,
      isDirty: map['is_dirty'] == 1 || map['is_dirty'] == true,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'student_id': studentId,
      'month': month,
      'year': year,
      'amount_due': amountDue,
      'amount_paid': amountPaid,
      'status': status,
      'payment_date': paymentDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'is_dirty': isDirty ? 1 : 0,
    };
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'student_id': studentId,
      'month': month,
      'year': year,
      'amount_due': amountDue,
      'amount_paid': amountPaid,
      'status': status,
      'payment_date': paymentDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}
