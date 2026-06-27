import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';

class LocalDataService {
  static final LocalDataService instance = LocalDataService._init();
  late SharedPreferences _prefs;
  bool _initialized = false;

  final Map<String, List<Map<String, dynamic>>> _data = {
    'admins': [],
    'teachers': [],
    'teacher_subject_authorization': [],
    'students': [],
    'parents': [],
    'attendance': [],
    'fees': [],
    'exams': [],
    'marks': [],
    'salary_records': [],
    'expenses': [],
    'announcements': [],
    'exam_schedules': [],
  };

  LocalDataService._init();

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();

    // Load tables from SharedPreferences or seed them if missing/empty
    bool isFirstRun = true;
    for (final table in _data.keys) {
      final jsonStr = _prefs.getString('db_table_$table');
      if (jsonStr != null) {
        try {
          final List<dynamic> list = json.decode(jsonStr);
          _data[table] = list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
          isFirstRun = false;
        } catch (e) {
          debugPrint('Error loading table $table from storage: $e');
          _data[table] = [];
        }
      } else {
        _data[table] = [];
      }
    }

    if (isFirstRun && _data['admins']!.isEmpty && _data['teachers']!.isEmpty) {
      _seedInitialData();
    }

    _initialized = true;
    debugPrint('LocalDataService initialized successfully!');
  }

  void _seedInitialData() {
    final nowStr = DateTime.now().toIso8601String();
    
    // Seed standard admin account
    _data['admins']!.add({
      'id': 'admin-uuid-static',
      'username': 'admin',
      'name': 'Academy Administrator',
      'password': 'admin123',
      'mobile_number': '0000000000',
      'auth_user_id': 'admin-uuid-static',
      'profile_picture': null,
      'created_at': nowStr,
      'updated_at': nowStr,
      'is_deleted': 0,
      'is_dirty': 0,
    });

    // Seed the 6 requested teachers
    final preloadedTeachers = [
      {'id': 'teacher-sajid', 'name': 'Sajid Ali', 'subject': 'Mathematics', 'mobile': '03001234567'},
      {'id': 'teacher-abubakar', 'name': 'Muhammad Abu Bakar', 'subject': 'Chemistry', 'mobile': '03001234568'},
      {'id': 'teacher-basit', 'name': 'Abdul Basit', 'subject': 'English', 'mobile': '03001234569'},
      {'id': 'teacher-nadeem', 'name': 'Nadeem Abbas', 'subject': 'Physics', 'mobile': '03001234570'},
      {'id': 'teacher-waris', 'name': 'Waris Ali', 'subject': 'Biology', 'mobile': '03001234571'},
      {'id': 'teacher-faizan', 'name': 'Faizan Haider', 'subject': 'Computer Science', 'mobile': '03001234572'},
    ];

    for (final t in preloadedTeachers) {
      _data['teachers']!.add({
        'id': t['id']!,
        'name': t['name']!,
        'password': 'teacher123',
        'mobile_number': t['mobile']!,
        'auth_user_id': t['id']!,
        'assigned_subject': t['subject']!,
        'profile_picture': null,
        'created_at': nowStr,
        'updated_at': nowStr,
        'is_deleted': 0,
        'is_dirty': 0,
      });
    }

    // Seed standard parent account
    _data['parents']!.add({
      'id': 'parent-uuid-mock',
      'mobile_number': '03007654321',
      'auth_user_id': 'parent-uuid-mock',
      'created_at': nowStr,
      'updated_at': nowStr,
      'is_deleted': 0,
      'is_dirty': 0,
    });

    // Seed 4 mock students (spread across 9th/10th, Boys/Girls, Bio/CS)
    final students = [
      {
        'id': 'student-1',
        'roll': '101',
        'name': 'Ali Khan',
        'father': 'Muhammad Khan',
        'class': 10,
        'section': 'Boys',
        'group': 'Computer Science',
        'mobile': '03007654321',
        'category': 'Regular',
        'concession': 0.0,
      },
      {
        'id': 'student-2',
        'roll': '102',
        'name': 'Zainab Bibi',
        'father': 'Liaqat Ali',
        'class': 10,
        'section': 'Girls',
        'group': 'Biology',
        'mobile': '03007654322',
        'category': 'Concession',
        'concession': 1000.0,
      },
      {
        'id': 'student-3',
        'roll': '103',
        'name': 'Usman Ahmed',
        'father': 'Farooq Ahmed',
        'class': 9,
        'section': 'Boys',
        'group': 'Biology',
        'mobile': '03007654323',
        'category': 'Free',
        'concession': 4000.0,
      },
      {
        'id': 'student-4',
        'roll': '104',
        'name': 'Fatima Sana',
        'father': 'Sanaullah',
        'class': 9,
        'section': 'Girls',
        'group': 'Computer Science',
        'mobile': '03007654324',
        'category': 'Regular',
        'concession': 0.0,
      },
    ];

    for (final s in students) {
      _data['students']!.add({
        'id': s['id'] as String,
        'roll_number': s['roll'] as String,
        'name': s['name'] as String,
        'father_name': s['father'] as String,
        'class': s['class'] as int,
        'section': s['section'] as String,
        'optional_group': s['group'] as String,
        'parent_mobile': s['mobile'] as String,
        'fee_category': s['category'] as String,
        'concession_amount': s['concession'] as double,
        'concession_reason': s['category'] == 'Concession' ? 'Sibling concession' : null,
        'free_reason': s['category'] == 'Free' ? 'Orphan student support' : null,
        'created_at': nowStr,
        'updated_at': nowStr,
        'is_deleted': 0,
        'is_dirty': 0,
      });

      // Pre-seed June 2026 and July 2026 Fee records
      final double concession = s['concession'] as double;
      final double due = 4000.0 - concession;
      
      // Paid for June
      _data['fees']!.add({
        'id': 'fee-june-${s['id']}',
        'student_id': s['id'] as String,
        'month': 'June',
        'year': 2026,
        'amount_due': due,
        'amount_paid': due,
        'status': due == 0 ? 'Paid' : 'Paid',
        'payment_date': nowStr,
        'created_at': nowStr,
        'updated_at': nowStr,
        'is_deleted': 0,
        'is_dirty': 0,
      });

      // Unpaid for July
      _data['fees']!.add({
        'id': 'fee-july-${s['id']}',
        'student_id': s['id'] as String,
        'month': 'July',
        'year': 2026,
        'amount_due': due,
        'amount_paid': 0.0,
        'status': due == 0 ? 'Paid' : 'Unpaid',
        'payment_date': null,
        'created_at': nowStr,
        'updated_at': nowStr,
        'is_deleted': 0,
        'is_dirty': 0,
      });
    }

    // Persist seeded data
    for (final table in _data.keys) {
      if (_data[table]!.isNotEmpty) {
        _saveTableToStorage(table);
      }
    }
    
    debugPrint('Seeded initial mock database records successfully.');
  }

  void _saveTableToStorage(String table) {
    try {
      final jsonStr = json.encode(_data[table]);
      _prefs.setString('db_table_$table', jsonStr);
    } catch (e) {
      debugPrint('Error saving table $table to storage: $e');
    }
  }

  // queryAll emulation
  Future<List<Map<String, dynamic>>> queryAll(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    bool includeDeleted = false,
  }) async {
    await init();
    final list = _data[table] ?? [];
    
    // Filter soft-deleted elements by default
    var filtered = list;
    if (!includeDeleted) {
      filtered = filtered.where((item) => item['is_deleted'] != 1 && item['is_deleted'] != true).toList();
    }

    // Apply simple where filters
    if (where != null && where.isNotEmpty && whereArgs != null) {
      final cleanWhere = where.replaceAll(' ', '').toLowerCase();
      final val = whereArgs.first;

      if (cleanWhere == 'auth_user_id=?') {
        filtered = filtered.where((item) => item['auth_user_id'] == val).toList();
      } else if (cleanWhere == 'id=?') {
        filtered = filtered.where((item) => item['id'] == val).toList();
      } else if (cleanWhere == 'mobile_number=?') {
        filtered = filtered.where((item) => item['mobile_number'] == val).toList();
      } else if (cleanWhere == 'student_id=?') {
        filtered = filtered.where((item) => item['student_id'] == val).toList();
      }
    }

    // Return copied lists/maps to avoid external modification of in-memory cache
    return filtered.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  // Insert emulation
  Future<int> insert(String table, Map<String, dynamic> values) async {
    await init();
    final list = _data[table] ?? [];
    final Map<String, dynamic> mutableValues = Map.from(values);

    if (mutableValues['id'] == null) {
      mutableValues['id'] = const Uuid().v4();
    }

    final nowStr = DateTime.now().toIso8601String();
    mutableValues['created_at'] = nowStr;
    mutableValues['updated_at'] = nowStr;
    mutableValues['is_dirty'] = 1;
    mutableValues['is_deleted'] = 0;

    list.add(mutableValues);
    _saveTableToStorage(table);

    return 1;
  }

  // Update emulation
  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    required String where,
    required List<Object?> whereArgs,
  }) async {
    await init();
    final list = _data[table] ?? [];
    final cleanWhere = where.replaceAll(' ', '').toLowerCase();
    final val = whereArgs.first;

    int updatedCount = 0;
    for (int i = 0; i < list.length; i++) {
      final item = list[i];
      bool matches = false;

      if (cleanWhere == 'id=?') {
        matches = item['id'] == val;
      } else if (cleanWhere == 'mobile_number=?') {
        matches = item['mobile_number'] == val;
      }

      if (matches) {
        final Map<String, dynamic> updatedItem = Map.from(item);
        values.forEach((k, v) {
          updatedItem[k] = v;
        });
        updatedItem['updated_at'] = DateTime.now().toIso8601String();
        updatedItem['is_dirty'] = 1;
        list[i] = updatedItem;
        updatedCount++;
      }
    }

    if (updatedCount > 0) {
      _saveTableToStorage(table);
    }

    return updatedCount;
  }

  // Soft Delete emulation
  Future<int> softDelete(
    String table, {
    required String where,
    required List<Object?> whereArgs,
  }) async {
    await init();
    final list = _data[table] ?? [];
    final cleanWhere = where.replaceAll(' ', '').toLowerCase();
    final val = whereArgs.first;

    int updatedCount = 0;
    for (int i = 0; i < list.length; i++) {
      final item = list[i];
      bool matches = false;

      if (cleanWhere == 'id=?') {
        matches = item['id'] == val;
      }

      if (matches) {
        final Map<String, dynamic> updatedItem = Map.from(item);
        updatedItem['is_deleted'] = 1;
        updatedItem['is_dirty'] = 1;
        updatedItem['updated_at'] = DateTime.now().toIso8601String();
        list[i] = updatedItem;
        updatedCount++;
      }
    }

    if (updatedCount > 0) {
      _saveTableToStorage(table);
    }

    return updatedCount;
  }

  // Raw query emulation
  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<Object?>? arguments]) async {
    await init();
    
    // Support SELECT COUNT(*) queries from main.dart
    final regExp = RegExp(r'SELECT\s+COUNT\(\*\)\s+as\s+count\s+FROM\s+(\w+)(?:\s+WHERE\s+is_deleted\s*=\s*0)?', caseSensitive: false);
    final match = regExp.firstMatch(sql);
    if (match != null) {
      final tableName = match.group(1)!;
      final list = _data[tableName] ?? [];
      final activeList = list.where((item) => item['is_deleted'] != 1 && item['is_deleted'] != true).toList();
      return [{'count': activeList.length}];
    }

    // Default return empty
    return [];
  }

  // Close emulator
  Future<void> close() async {
    // No-op for in-memory
  }

  // Export all tables to a backup file
  Future<bool> backupData(String filePath) async {
    try {
      await init();
      final Map<String, dynamic> backup = {};
      for (final table in _data.keys) {
        backup[table] = _data[table];
      }
      final jsonStr = json.encode(backup);
      final file = File(filePath);
      await file.writeAsString(jsonStr);
      return true;
    } catch (e) {
      debugPrint('Backup error: $e');
      return false;
    }
  }

  // Restore all tables from a backup file
  Future<bool> restoreData(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;
      final jsonStr = await file.readAsString();
      final Map<String, dynamic> backup = json.decode(jsonStr);
      
      for (final table in _data.keys) {
        if (backup.containsKey(table)) {
          final List<dynamic> list = backup[table];
          _data[table] = list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
          _saveTableToStorage(table);
        }
      }
      return true;
    } catch (e) {
      debugPrint('Restore error: $e');
      return false;
    }
  }

  // Get salary settings from SharedPreferences
  Map<String, dynamic> getSalarySettings() {
    final str = _prefs.getString('salary_settings');
    if (str != null) {
      try {
        return Map<String, dynamic>.from(json.decode(str));
      } catch (e) {
        debugPrint('Error decoding salary settings: $e');
      }
    }
    return {
      'academy_share_pct': 33.0,
      'teaching_pool_pct': 67.0,
      'teacher_shares': <String, dynamic>{}, // teacherId -> manualPct (String representation of double or double)
      'override_subject_ratios': false,
      'bio_share_override': 0.0,
      'cs_share_override': 0.0,
    };
  }

  // Save salary settings to SharedPreferences
  Future<void> saveSalarySettings(Map<String, dynamic> settings) async {
    await _prefs.setString('salary_settings', json.encode(settings));
  }
}
