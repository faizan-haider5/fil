import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/local_data_service.dart';

enum UserRole { admin, teacher, parent, guest }

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  UserRole _role = UserRole.guest;
  UserRole get role => _role;

  String? _userId;
  String? get userId => _userId;

  String? _name;
  String? get name => _name;

  String? _mobileNumber;
  String? get mobileNumber => _mobileNumber;

  AuthProvider() {
    _loadSession();
  }

  // Load saved session on app start
  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('is_authenticated') ?? false;
    if (_isAuthenticated) {
      final roleStr = prefs.getString('user_role') ?? 'guest';
      _role = _parseRole(roleStr);
      _userId = prefs.getString('user_id');
      _name = prefs.getString('user_name');
      _mobileNumber = prefs.getString('user_mobile');
    }
    notifyListeners();
  }

  // Save session info
  Future<void> _saveSession(String id, String name, String mobile, UserRole role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', true);
    await prefs.setString('user_id', id);
    await prefs.setString('user_name', name);
    await prefs.setString('user_mobile', mobile);
    await prefs.setString('user_role', role.name);

    _isAuthenticated = true;
    _userId = id;
    _name = name;
    _mobileNumber = mobile;
    _role = role;
    notifyListeners();
  }

  UserRole _parseRole(String roleStr) {
    switch (roleStr) {
      case 'admin':
        return UserRole.admin;
      case 'teacher':
        return UserRole.teacher;
      case 'parent':
        return UserRole.parent;
      default:
        return UserRole.guest;
    }
  }

  // Login handler with offline-only check
  Future<bool> login(String usernameOrMobile, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = LocalDataService.instance;

      // 1. Check admins first (including custom credentials in DB)
      final adminRows = await db.queryAll('admins');
      final admin = adminRows.firstWhere(
        (a) => (a['username'] == usernameOrMobile || a['mobile_number'] == usernameOrMobile),
        orElse: () => <String, dynamic>{},
      );

      if (admin.isNotEmpty) {
        final dbPassword = admin['password'] ?? 'admin123';
        if (password == dbPassword) {
          await _saveSession(
            admin['id'] as String,
            admin['name'] ?? admin['username'] as String,
            admin['mobile_number'] as String,
            UserRole.admin,
          );
          _isLoading = false;
          return true;
        }
      }

      // Hardcoded fallback admin check
      if (usernameOrMobile == 'admin' && password == 'admin123') {
        await _saveSession('admin-uuid-static', 'Academy Administrator', '0000000000', UserRole.admin);
        _isLoading = false;
        return true;
      }

      // 2. Query LocalDataService for teachers
      final teacherRows = await db.queryAll('teachers');
      final teacher = teacherRows.firstWhere(
        (t) => (t['mobile_number'] == usernameOrMobile || t['name'] == usernameOrMobile),
        orElse: () => <String, dynamic>{},
      );

      if (teacher.isNotEmpty) {
        final dbPassword = teacher['password'] ?? 'teacher123';
        if (password == dbPassword) {
          await _saveSession(
            teacher['id'] as String,
            teacher['name'] as String,
            teacher['mobile_number'] as String,
            UserRole.teacher,
          );
          _isLoading = false;
          return true;
        }
      }

      // 3. Query LocalDataService for parents
      final parentRows = await db.queryAll('parents');
      final parent = parentRows.firstWhere(
        (p) => p['mobile_number'] == usernameOrMobile,
        orElse: () => <String, dynamic>{},
      );

      if (parent.isNotEmpty && (password == 'parent123' || password == 'password')) {
        await _saveSession(
          parent['id'] as String,
          'Parent Account',
          parent['mobile_number'] as String,
          UserRole.parent,
        );
        _isLoading = false;
        return true;
      }

      _isLoading = false;
      return false; // Authentication failed
    } catch (e) {
      debugPrint('Login error: $e');
      _isLoading = false;
      return false;
    }
  }

  // Refresh dynamic session info on edit profile
  Future<void> refreshSession(String name, String mobile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('user_mobile', mobile);
    _name = name;
    _mobileNumber = mobile;
    notifyListeners();
  }

  // Logout handler
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _isAuthenticated = false;
    _role = UserRole.guest;
    _userId = null;
    _name = null;
    _mobileNumber = null;

    notifyListeners();
  }
}
