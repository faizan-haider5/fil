import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'constants.dart';
import 'theme.dart';
import 'services/local_data_service.dart';
import 'services/pdf_service.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Local Database Service
  try {
    await LocalDataService.instance.init();
  } catch (e, stack) {
    debugPrint('Error initializing LocalDataService: $e');
    debugPrint(stack.toString());
  }

  runApp(const MyApp());
}


class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'The Excellent Science Academy Chiniot',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        home: const PortalRootScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// Custom Route transition for Slide-Right
class SlideRightRoute extends PageRouteBuilder {
  final Widget page;
  SlideRightRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
}

// Fade + Slide animation widget on screen load
class FadeInSlideWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Offset offset;

  const FadeInSlideWidget({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 600),
    this.offset = const Offset(0.0, 0.1),
  });

  @override
  State<FadeInSlideWidget> createState() => _FadeInSlideWidgetState();
}

class _FadeInSlideWidgetState extends State<FadeInSlideWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}

// Tap scale tactile feedback widget
class TapScaleWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const TapScaleWidget({super.key, required this.child, this.onTap});

  @override
  State<TapScaleWidget> createState() => _TapScaleWidgetState();
}

class _TapScaleWidgetState extends State<TapScaleWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
    _scale = _controller;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => widget.onTap != null ? _controller.reverse() : null,
      onTapUp: (_) {
        if (widget.onTap != null) {
          _controller.forward();
          widget.onTap!();
        }
      },
      onTapCancel: () => widget.onTap != null ? _controller.forward() : null,
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}

// Fee Status Pill Badge Builder
Widget buildFeeStatusBadge(String status) {
  Color bgColor;
  Color textColor;
  switch (status.toLowerCase()) {
    case 'paid':
      bgColor = Colors.green.withValues(alpha: 0.12);
      textColor = Colors.green.shade800;
      break;
    case 'unpaid':
      bgColor = Colors.red.withValues(alpha: 0.12);
      textColor = Colors.red.shade800;
      break;
    case 'partial':
    default:
      bgColor = Colors.amber.withValues(alpha: 0.15);
      textColor = Colors.amber.shade900;
      break;
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: textColor.withValues(alpha: 0.3), width: 1),
    ),
    child: Text(
      status.toUpperCase(),
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 12,
        letterSpacing: 0.5,
      ),
    ),
  );
}

// Widget to draw profile pictures or fallbacks dynamically
Widget buildProfileAvatar(String? profilePic, {String name = 'User', double radius = 24, double? iconSize, Color? ringColor}) {
  Widget avatarWidget;
  if (profilePic == null || profilePic.isEmpty) {
    String initials = 'U';
    final cleanName = name.trim();
    if (cleanName.isNotEmpty) {
      final nameParts = cleanName.split(RegExp(r'\s+'));
      if (nameParts.length == 1) {
        initials = nameParts[0].substring(0, nameParts[0].length >= 2 ? 2 : 1).toUpperCase();
      } else if (nameParts.length > 1) {
        initials = (nameParts[0][0] + nameParts[nameParts.length - 1][0]).toUpperCase();
      }
    }
    avatarWidget = CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  } else if (profilePic.startsWith('avatar:')) {
    final index = int.tryParse(profilePic.split(':')[1]) ?? 1;
    String emoji = '👨‍💼';
    Color bg = Colors.blue.shade100;
    switch (index) {
      case 1: emoji = '👨‍💼'; bg = Colors.blue.shade100; break;
      case 2: emoji = '👩‍💼'; bg = Colors.teal.shade100; break;
      case 3: emoji = '👨‍🏫'; bg = Colors.green.shade100; break;
      case 4: emoji = '👩‍🏫'; bg = Colors.amber.shade100; break;
      case 5: emoji = '🧑‍💻'; bg = Colors.purple.shade100; break;
      case 6: emoji = '👩‍💻'; bg = Colors.pink.shade100; break;
    }
    avatarWidget = CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: Center(
        child: Text(emoji, style: TextStyle(fontSize: radius * 1.1, height: 1.0)),
      ),
    );
  } else {
    try {
      String cleanedBase64 = profilePic;
      if (profilePic.contains(',')) {
        cleanedBase64 = profilePic.split(',')[1];
      }
      final bytes = base64Decode(cleanedBase64);
      avatarWidget = CircleAvatar(
        radius: radius,
        backgroundImage: MemoryImage(bytes),
      );
    } catch (e) {
      avatarWidget = CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        child: Icon(Icons.broken_image, size: iconSize ?? radius, color: AppColors.danger),
      );
    }
  }

  if (ringColor != null) {
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: 2.5),
      ),
      child: avatarWidget,
    );
  }
  return avatarWidget;
}

// Dialog to select profile picture avatar or paste base64
class AvatarPickerDialog extends StatefulWidget {
  final String? currentAvatar;
  const AvatarPickerDialog({super.key, this.currentAvatar});

  @override
  State<AvatarPickerDialog> createState() => _AvatarPickerDialogState();
}

class _AvatarPickerDialogState extends State<AvatarPickerDialog> {
  final TextEditingController _base64Controller = TextEditingController();
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentAvatar;
    if (_selected != null && !_selected!.startsWith('avatar:')) {
      _base64Controller.text = _selected!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AlertDialog(
      title: const Text('Change Profile Picture'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select a preset styled avatar:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(6, (i) {
                final avatarKey = 'avatar:${i + 1}';
                final isSelected = _selected == avatarKey;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selected = avatarKey;
                      _base64Controller.clear();
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? AppColors.primary : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: buildProfileAvatar(avatarKey, radius: 28),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),
            const Text('Or paste custom image Base64 string:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _base64Controller,
              decoration: AppStyles.flatInputDecoration(
                labelText: 'Base64 String',
                context: context,
                hintText: 'data:image/png;base64,...',
              ),
              maxLines: 3,
              onChanged: (val) {
                if (val.isNotEmpty) {
                  setState(() {
                    _selected = val;
                  });
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _selected),
          style: AppStyles.flatButtonStyle(backgroundColor: AppColors.primary),
          child: const Text('Save Picture'),
        ),
      ],
    );
  }
}

// Root Screen routing either to Login or corresponding Portals
class PortalRootScreen extends StatelessWidget {
  const PortalRootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    
    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }
    
    switch (auth.role) {
      case UserRole.admin:
        return const AdminPortal();
      case UserRole.teacher:
        return const TeacherPortal();
      case UserRole.parent:
        return const ParentPortalNoLoginScreen();
      default:
        return const LoginScreen();
    }
  }
}

// ---------------- LOGIN SCREEN ----------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  
  UserRole _selectedRole = UserRole.admin;
  String _errorMessage = '';

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _errorMessage = '';
    });

    final auth = context.read<AuthProvider>();
    final success = await auth.login(_usernameCtrl.text, _passwordCtrl.text);

    if (!success) {
      setState(() {
        _errorMessage = 'Invalid username, mobile number or password.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0A0E17), const Color(0xFF161B22)]
                : [const Color(0xFF1A237E), const Color(0xFF3949AB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: FadeInSlideWidget(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 450),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.15),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Prominent Academy Logo - Floating logo container
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          image: const DecorationImage(
                            image: AssetImage('assets/images/logo.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Text(
                        'THE EXCELLENT SCIENCE ACADEMY',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent, // Gold color #FFB300
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Text(
                        'CHINIOT',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent, // Gold color #FFB300
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Academy Management Portal',
                        style: TextStyle(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      
                      // Role Selector Pill Buttons
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkBackground : Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _roleTabButton('Admin', UserRole.admin),
                            ),
                            Expanded(
                              child: _roleTabButton('Teacher', UserRole.teacher),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      
                      // Form Fields
                      TextFormField(
                        controller: _usernameCtrl,
                        decoration: AppStyles.flatInputDecoration(
                          labelText: 'Username / Mobile',
                          context: context,
                          prefixIcon: const Icon(
                            Icons.person,
                            color: AppColors.primary,
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'This field is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: true,
                        decoration: AppStyles.flatInputDecoration(
                          labelText: 'Password',
                          context: context,
                          prefixIcon: const Icon(Icons.lock, color: AppColors.primary),
                          hintText: _selectedRole == UserRole.admin 
                              ? 'e.g. admin123' 
                              : 'e.g. teacher123',
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Password is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              SlideRightRoute(page: const ForgotPasswordScreen()),
                            );
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      
                      if (_errorMessage.isNotEmpty) ...[
                        Text(
                          _errorMessage,
                          style: const TextStyle(color: AppColors.danger, fontSize: 13),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      auth.isLoading
                          ? const CircularProgressIndicator(color: AppColors.accent)
                          : Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: TapScaleWidget(
                                    onTap: _handleLogin,
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(30),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary.withValues(alpha: 0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: const Text(
                                        'LOG IN',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.0,
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    const Expanded(child: Divider()),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Text(
                                        'OR',
                                        style: TextStyle(
                                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const Expanded(child: Divider()),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: TapScaleWidget(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        SlideRightRoute(page: const ParentPortalNoLoginScreen()),
                                      );
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: AppColors.secondary, width: 1.5),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.family_restroom, color: AppColors.secondary, size: 20),
                                          SizedBox(width: 8),
                                          Text(
                                            'PARENT PORTAL (NO LOGIN)',
                                            style: TextStyle(
                                              color: AppColors.secondary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleTabButton(String label, UserRole role) {
    final isSelected = _selectedRole == role;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
          _errorMessage = '';
        });
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isSelected
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}

// ---------------- ADMIN PORTAL ----------------
class AdminPortal extends StatefulWidget {
  const AdminPortal({super.key});

  @override
  State<AdminPortal> createState() => _AdminPortalState();
}

class _AdminPortalState extends State<AdminPortal> {
  int _currentIndex = 0;
  String? _adminProfilePic;
  String _adminName = 'Administrator';

  @override
  void initState() {
    super.initState();
    _loadAdminProfilePic();
  }

  Future<void> _loadAdminProfilePic() async {
    final auth = context.read<AuthProvider>();
    final admins = await LocalDataService.instance.queryAll('admins');
    final activeAdmin = admins.firstWhere((a) => a['id'] == auth.userId, orElse: () => {});
    if (activeAdmin.isNotEmpty && mounted) {
      setState(() {
        _adminProfilePic = activeAdmin['profile_picture'] as String?;
        _adminName = activeAdmin['name'] ?? activeAdmin['username'] ?? 'Administrator';
      });
      // Sync names to AuthProvider so UI updates immediately!
      await auth.refreshSession(_adminName, activeAdmin['mobile_number'] ?? '0000000000');
    }
  }

  Widget _getPortalScreen(int index) {
    switch (index) {
      case 0: return const AdminDashboardScreen();
      case 1: return const AdminStudentScreen();
      case 2: return const AdminAttendanceScreen();
      case 3: return const AdminFeeScreen();
      case 4: return const AdminExamScreen();
      case 5: return const AdminTeacherScreen();
      case 6: return const AdminSubjectAuthScreen();
      case 7: return const AdminSalaryScreen();
      case 8: return const AdminExpenseScreen();
      case 9: return const AdminReportsScreen();
      case 10: return const AdminSalarySettingsScreen();
      case 11: return AdminProfileScreen(onProfileUpdated: _loadAdminProfilePic);
      default: return const AdminDashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, Color(0xFF3949AB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        title: const Text(
          'ESA ADMIN PORTAL',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          InkWell(
            onTap: () {
              setState(() {
                _currentIndex = 11; // Edit Profile Index
              });
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              child: Row(
                children: [
                  Text(
                    auth.name ?? 'Admin',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  buildProfileAvatar(
                    _adminProfilePic,
                    name: auth.name ?? 'Admin',
                    radius: 18,
                    ringColor: AppColors.accent, // Gold Ring border for Admin
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, Color(0xFF3949AB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    buildProfileAvatar(
                      _adminProfilePic,
                      name: auth.name ?? 'Admin',
                      radius: 30,
                      ringColor: AppColors.accent, // Gold Ring border for Admin
                    ),
                    const SizedBox(height: 10),
                    Text(
                      auth.name ?? 'Administrator',
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      'Principal Portal',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerItem(0, Icons.dashboard, 'Dashboard'),
                  _drawerItem(1, Icons.people, 'Student Management'),
                  _drawerItem(2, Icons.how_to_reg, 'Attendance'),
                  _drawerItem(3, Icons.payments, 'Fee Management'),
                  _drawerItem(4, Icons.assignment, 'Examination & Results'),
                  const Divider(),
                  _drawerItem(5, Icons.supervisor_account, 'Teacher Management'),
                  _drawerItem(6, Icons.gavel, 'Subject Authorization'),
                  _drawerItem(7, Icons.monetization_on, 'Salary Management'),
                  _drawerItem(8, Icons.receipt_long, 'Expense Handler'),
                  _drawerItem(9, Icons.bar_chart, 'Reports'),
                  _drawerItem(10, Icons.settings_suggest, 'Salary Settings'),
                  _drawerItem(11, Icons.person_outline, 'Edit Profile'),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.danger),
                    title: const Text('Logout', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
                    onTap: () async {
                      Navigator.pop(context);
                      await auth.logout();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: FadeInSlideWidget(
        key: ValueKey<int>(_currentIndex),
        child: _getPortalScreen(_currentIndex),
      ),
      bottomNavigationBar: _currentIndex <= 4
          ? BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: Colors.grey,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Students'),
                BottomNavigationBarItem(icon: Icon(Icons.how_to_reg), label: 'Attendance'),
                BottomNavigationBarItem(icon: Icon(Icons.payments), label: 'Fees'),
                BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Exams'),
              ],
            )
          : null,
    );
  }

  Widget _drawerItem(int index, IconData icon, String title) {
    final isSelected = _currentIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.primary : Colors.grey),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppColors.primary : null,
        ),
      ),
      selected: isSelected,
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _currentIndex = index;
        });
      },
    );
  }
}

// ---------------- ADMIN SCREEN SUB-WIDGETS ----------------

// 1. Admin Dashboard Screen
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _totalStudents = 0;
  int _boys = 0;
  int _girls = 0;
  int _bioCount = 0;
  int _csCount = 0;
  double _monthlyCollection = 0.0;
  double _outstandingFees = 0.0;
  double _attendanceRate = 100.0;

  // Controllers for Quick Entry
  final _expDescCtrl = TextEditingController();
  final _expAmountCtrl = TextEditingController();
  String _expCategory = 'Miscellaneous';

  final _announcementCtrl = TextEditingController();

  final _examNameCtrl = TextEditingController();
  String _examType = 'Weekly';
  final _examDateCtrl = TextEditingController(text: '2026-07-10');
  final _examMarksCtrl = TextEditingController(text: '50');

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final db = LocalDataService.instance;
    
    // Students
    final students = await db.queryAll('students');
    _totalStudents = students.length;
    _boys = students.where((s) => s['section'] == 'Boys').length;
    _girls = students.where((s) => s['section'] == 'Girls').length;
    _bioCount = students.where((s) => s['optional_group'] == 'Biology').length;
    _csCount = students.where((s) => s['optional_group'] == 'Computer Science').length;

    // Fees calculation
    final fees = await db.queryAll('fees');
    _monthlyCollection = fees.fold(0.0, (sum, f) => sum + (f['amount_paid'] as num).toDouble());
    _outstandingFees = fees.fold(0.0, (sum, f) => sum + ((f['amount_due'] as num).toDouble() - (f['amount_paid'] as num).toDouble()));

    // Attendance rate
    final attendance = await db.queryAll('attendance');
    if (attendance.isNotEmpty) {
      final present = attendance.where((a) => a['status'] == 'Present').length;
      _attendanceRate = (present / attendance.length) * 100;
    }

    if (mounted) setState(() {});
  }

  void _saveQuickExpense() async {
    final amt = double.tryParse(_expAmountCtrl.text);
    final desc = _expDescCtrl.text.trim();
    if (amt == null || amt <= 0 || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid description and amount.')),
      );
      return;
    }

    final db = LocalDataService.instance;
    await db.insert('expenses', {
      'description': desc,
      'amount': amt,
      'category': _expCategory,
      'expense_date': DateTime.now().toIso8601String().substring(0, 10),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Expense logged successfully!'), backgroundColor: Colors.green),
    );

    _expDescCtrl.clear();
    _expAmountCtrl.clear();
    _loadDashboardData();
  }

  void _postNotice() async {
    final text = _announcementCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter announcement text.')),
      );
      return;
    }

    final db = LocalDataService.instance;
    await db.insert('announcements', {
      'title': 'General Notice',
      'content': text,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notice posted to teacher dashboard!'), backgroundColor: Colors.green),
    );

    _announcementCtrl.clear();
  }

  void _scheduleExam() async {
    final name = _examNameCtrl.text.trim();
    final marks = double.tryParse(_examMarksCtrl.text) ?? 50.0;
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter exam subject/name.')),
      );
      return;
    }

    final db = LocalDataService.instance;
    await db.insert('exam_schedules', {
      'exam_type': _examType,
      'subject': name,
      'exam_date': _examDateCtrl.text,
      'total_marks': marks,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exam scheduled successfully!'), backgroundColor: Colors.green),
    );

    _examNameCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Academy Quick Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildStatsCard('Total Students', '$_totalStudents', Icons.school, AppColors.primary),
              _buildStatsCard('Boys / Girls', '$_boys / $_girls', Icons.people_outline, AppColors.secondary),
              _buildStatsCard('Bio / CS Group', '$_bioCount / $_csCount', Icons.biotech, AppColors.warning),
              _buildStatsCard('Attendance Rate', '${_attendanceRate.toStringAsFixed(1)}%', Icons.fact_check, AppColors.success),
              _buildStatsCard('Collected Fees', 'Rs. ${_monthlyCollection.toStringAsFixed(0)}', Icons.payment, AppColors.success),
              _buildStatsCard('Outstanding Fees', 'Rs. ${_outstandingFees.toStringAsFixed(0)}', Icons.money_off, AppColors.danger),
            ],
          ),
          const SizedBox(height: 24),
          
          if (MediaQuery.of(context).size.width > 700)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildQuickExpenseCard(context)),
                const SizedBox(width: 16),
                Expanded(child: _buildNoticeComposerCard(context)),
              ],
            )
          else ...[
            _buildQuickExpenseCard(context),
            const SizedBox(height: 16),
            _buildNoticeComposerCard(context),
          ],
          
          const SizedBox(height: 16),
          _buildExamSchedulerCard(context),
          const SizedBox(height: 24),
          const Text('Operational Notes (Stage 3)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: AppStyles.flatCardDecoration(context),
            child: const Text(
              'All management screens are active in full offline sandbox mode. SharedPreferences JSON handles instant local reads and updates. Profile pictures, report configurations, announcements, exam schedules, and bulk student promotions can be fully managed without active network connections.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickExpenseCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.flatCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Daily Expense Quick Entry', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 12),
          TextField(
            controller: _expDescCtrl,
            decoration: const InputDecoration(labelText: 'Expense Description', hintText: 'e.g. Electricity bill'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _expAmountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (Rs.)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _expCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'Utility Bills', child: Text('Utilities')),
                    DropdownMenuItem(value: 'Rent', child: Text('Rent')),
                    DropdownMenuItem(value: 'Stationery', child: Text('Stationery')),
                    DropdownMenuItem(value: 'Salaries', child: Text('Salaries')),
                    DropdownMenuItem(value: 'Miscellaneous', child: Text('Misc')),
                  ],
                  onChanged: (val) => setState(() => _expCategory = val!),
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Expense'),
              onPressed: _saveQuickExpense,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeComposerCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.flatCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Post Notice / Announcement', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 12),
          TextField(
            controller: _announcementCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Announcement Text', hintText: 'Compose a notice for teachers...'),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Post Announcement'),
              onPressed: _postNotice,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamSchedulerCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.flatCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Schedule Upcoming Exam', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _examNameCtrl,
                  decoration: const InputDecoration(labelText: 'Exam Subject / Topic', hintText: 'e.g. Physics Chapter 3'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _examType,
                  decoration: const InputDecoration(labelText: 'Exam Type'),
                  items: const [
                    DropdownMenuItem(value: 'Weekly', child: Text('Weekly Test')),
                    DropdownMenuItem(value: 'Monthly', child: Text('Monthly Test')),
                    DropdownMenuItem(value: 'Series', child: Text('Series Test')),
                  ],
                  onChanged: (val) => setState(() => _examType = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _examDateCtrl,
                  decoration: const InputDecoration(labelText: 'Schedule Date (YYYY-MM-DD)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _examMarksCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total Marks'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: const Text('Schedule Exam'),
              onPressed: _scheduleExam,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(String title, String val, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 5,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 18),
                    ),
                  ],
                ),
                Text(
                  val,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 2. Student Management Screen
class AdminStudentScreen extends StatefulWidget {
  const AdminStudentScreen({super.key});

  @override
  State<AdminStudentScreen> createState() => _AdminStudentScreenState();
}

class _AdminStudentScreenState extends State<AdminStudentScreen> {
  List<Map<String, dynamic>> _students = [];
  bool _isLoading = true;
  Set<String> _unpaidStudentIds = {};
  
  // Filters
  int? _classFilter;
  String? _sectionFilter;
  String? _groupFilter;
  
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    final db = LocalDataService.instance;
    final all = await db.queryAll('students');
    
    // Fee reminder flag check: July 2026 unpaid student IDs
    final fees = await db.queryAll('fees');
    _unpaidStudentIds = fees
        .where((f) => f['month'] == 'July' && f['year'] == 2026 && f['status'] == 'Unpaid')
        .map((f) => f['student_id'] as String)
        .toSet();

    // Apply filters
    var filtered = all;
    if (_classFilter != null) {
      filtered = filtered.where((s) => s['class'] == _classFilter).toList();
    }
    if (_sectionFilter != null) {
      filtered = filtered.where((s) => s['section'] == _sectionFilter).toList();
    }
    if (_groupFilter != null) {
      filtered = filtered.where((s) => s['optional_group'] == _groupFilter).toList();
    }
    if (_searchCtrl.text.isNotEmpty) {
      final query = _searchCtrl.text.toLowerCase();
      filtered = filtered.where((s) => 
        (s['name'] as String).toLowerCase().contains(query) ||
        (s['roll_number'] as String).toLowerCase().contains(query)
      ).toList();
    }

    if (mounted) {
      setState(() {
        _students = filtered;
        _isLoading = false;
      });
    }
  }

  void _showAddStudentDialog([Map<String, dynamic>? student]) {
    final isEdit = student != null;
    final rollCtrl = TextEditingController(text: isEdit ? student['roll_number'] : '');
    final nameCtrl = TextEditingController(text: isEdit ? student['name'] : '');
    final fatherCtrl = TextEditingController(text: isEdit ? student['father_name'] : '');
    final parentMobileCtrl = TextEditingController(text: isEdit ? student['parent_mobile'] : '');
    final concessionCtrl = TextEditingController(text: isEdit ? (student['concession_amount']?.toString() ?? '0') : '0');
    final concessionReasonCtrl = TextEditingController(text: isEdit ? student['concession_reason'] : '');
    final freeReasonCtrl = TextEditingController(text: isEdit ? student['free_reason'] : '');

    int sClass = isEdit ? student['class'] : 9;
    String section = isEdit ? student['section'] : 'Boys';
    String group = isEdit ? student['optional_group'] : 'Biology';
    String category = isEdit ? student['fee_category'] : 'Regular';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Student Details' : 'Add New Student'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: rollCtrl, decoration: const InputDecoration(labelText: 'Roll Number')),
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Student Name')),
                    TextField(controller: fatherCtrl, decoration: const InputDecoration(labelText: 'Father Name')),
                    TextField(controller: parentMobileCtrl, decoration: const InputDecoration(labelText: 'Parent Mobile Number')),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text('Class: '),
                        DropdownButton<int>(
                          value: sClass,
                          items: const [
                            DropdownMenuItem(value: 9, child: Text('9th')),
                            DropdownMenuItem(value: 10, child: Text('10th')),
                          ],
                          onChanged: (val) => setDialogState(() => sClass = val!),
                        ),
                        const SizedBox(width: 20),
                        const Text('Section: '),
                        DropdownButton<String>(
                          value: section,
                          items: const [
                            DropdownMenuItem(value: 'Boys', child: Text('Boys')),
                            DropdownMenuItem(value: 'Girls', child: Text('Girls')),
                          ],
                          onChanged: (val) => setDialogState(() => section = val!),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Group: '),
                        DropdownButton<String>(
                          value: group,
                          items: const [
                            DropdownMenuItem(value: 'Biology', child: Text('Biology')),
                            DropdownMenuItem(value: 'Computer Science', child: Text('Computer Science')),
                          ],
                          onChanged: (val) => setDialogState(() => group = val!),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text('Fee Type: '),
                        DropdownButton<String>(
                          value: category,
                          items: const [
                            DropdownMenuItem(value: 'Regular', child: Text('Regular (4,000)')),
                            DropdownMenuItem(value: 'Concession', child: Text('Concession')),
                            DropdownMenuItem(value: 'Free', child: Text('Free Student')),
                          ],
                          onChanged: (val) => setDialogState(() => category = val!),
                        ),
                      ],
                    ),
                    if (category == 'Concession') ...[
                      TextField(controller: concessionCtrl, decoration: const InputDecoration(labelText: 'Concession Amount')),
                      TextField(controller: concessionReasonCtrl, decoration: const InputDecoration(labelText: 'Reason for Concession')),
                    ],
                    if (category == 'Free') ...[
                      TextField(controller: freeReasonCtrl, decoration: const InputDecoration(labelText: 'Reason for Free Class')),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    final db = LocalDataService.instance;
                    final concessionVal = double.tryParse(concessionCtrl.text) ?? 0.0;
                    
                    final Map<String, dynamic> data = {
                      'roll_number': rollCtrl.text,
                      'name': nameCtrl.text,
                      'father_name': fatherCtrl.text,
                      'parent_mobile': parentMobileCtrl.text,
                      'class': sClass,
                      'section': section,
                      'optional_group': group,
                      'fee_category': category,
                      'concession_amount': category == 'Free' ? 4000.0 : (category == 'Concession' ? concessionVal : 0.0),
                      'concession_reason': category == 'Concession' ? concessionReasonCtrl.text : null,
                      'free_reason': category == 'Free' ? freeReasonCtrl.text : null,
                    };

                    if (isEdit) {
                      await db.update('students', data, where: 'id = ?', whereArgs: [student['id']]);
                    } else {
                      await db.insert('students', data);
                    }

                    Navigator.pop(context);
                    _loadStudents();
                  },
                  child: const Text('Save Student'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteStudent(String id) async {
    await LocalDataService.instance.softDelete('students', where: 'id = ?', whereArgs: [id]);
    _loadStudents();
  }

  void _promoteStudent(Map<String, dynamic> student) async {
    final db = LocalDataService.instance;
    if (student['class'] == 9) {
      await db.update('students', {'class': 10}, where: 'id = ?', whereArgs: [student['id']]);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${student['name']} promoted to 10th class successfully!'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${student['name']} is already in 10th class.')),
      );
    }
    _loadStudents();
  }

  void _promoteAll9thTo10th() async {
    final db = LocalDataService.instance;
    final all = await db.queryAll('students');
    final ninthClass = all.where((s) => s['class'] == 9).toList();
    
    if (ninthClass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No 9th class students found to promote.')),
      );
      return;
    }

    int promotedCount = 0;
    for (final s in ninthClass) {
      await db.update('students', {'class': 10}, where: 'id = ?', whereArgs: [s['id']]);
      promotedCount++;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Successfully promoted $promotedCount students to 10th class!'), backgroundColor: Colors.green),
    );
    _loadStudents();
  }

  void _showStudentDetailDialog(Map<String, dynamic> student) async {
    final db = LocalDataService.instance;
    
    // Attendance streak calculations
    final allAttendance = await db.queryAll('attendance');
    final studentAttendance = allAttendance.where((a) => a['student_id'] == student['id']).toList();

    double streakPct = 100.0;
    if (studentAttendance.isNotEmpty) {
      final presents = studentAttendance.where((a) => a['status'] == 'Present').length;
      streakPct = (presents / studentAttendance.length) * 100;
    }

    Color streakColor = Colors.green;
    if (streakPct < 60) {
      streakColor = Colors.red;
    } else if (streakPct < 75) {
      streakColor = Colors.orange;
    }

    // Results line chart
    final allMarks = await db.queryAll('marks');
    final studentMarks = allMarks.where((m) => m['student_id'] == student['id']).toList();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${student['name']} - Student Profile'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Roll Number', student['roll_number'].toString()),
                _buildDetailRow('Father Name', student['father_name'] as String),
                _buildDetailRow('Class', '${student['class']}th Class'),
                _buildDetailRow('Section', student['section'] as String),
                _buildDetailRow('Optional Group', student['optional_group'] as String),
                _buildDetailRow('Parent Mobile', student['parent_mobile'] as String),
                _buildDetailRow('Fee Category', student['fee_category'] as String),
                if (student['concession_amount'] > 0)
                  _buildDetailRow('Concession Amount', 'Rs. ${student['concession_amount']}'),
                const Divider(),
                const SizedBox(height: 8),
                const Text('Attendance Streak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(color: streakColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${streakPct.toStringAsFixed(1)}% Attendance Streak',
                      style: TextStyle(fontWeight: FontWeight.bold, color: streakColor, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                const Text('Progress Analysis Chart', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                StudentResultChart(marks: studentMarks),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            if (student['class'] == 9)
              ElevatedButton.icon(
                icon: const Icon(Icons.arrow_upward),
                label: const Text('Promote to 10th'),
                onPressed: () {
                  Navigator.pop(context);
                  _promoteStudent(student);
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Future<void> _exportStudentsPDF() async {
    final rows = _students.map((s) => [
      s['roll_number'] as String,
      s['name'] as String,
      s['class'].toString(),
      s['section'] as String,
      s['optional_group'] as String,
      s['fee_category'] as String,
    ]).toList();

    await PDFService.instance.generateTableReport(
      reportTitle: 'Academy Students Directory',
      headers: ['Roll #', 'Student Name', 'Class', 'Section', 'Group', 'Fee Category'],
      rows: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search & Filter controls
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: const InputDecoration(labelText: 'Search by Roll / Name', prefixIcon: Icon(Icons.search)),
                      onChanged: (val) => _loadStudents(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _showAddStudentDialog(),
                    style: AppStyles.flatButtonStyle(backgroundColor: AppColors.primary, paddingVertical: 12),
                    child: const Text('+ ADD'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const Text('Class: '),
                    DropdownButton<int?>(
                      value: _classFilter,
                      hint: const Text('All'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All')),
                        DropdownMenuItem(value: 9, child: Text('9th')),
                        DropdownMenuItem(value: 10, child: Text('10th')),
                      ],
                      onChanged: (val) {
                        setState(() => _classFilter = val);
                        _loadStudents();
                      },
                    ),
                    const SizedBox(width: 16),
                    const Text('Section: '),
                    DropdownButton<String?>(
                      value: _sectionFilter,
                      hint: const Text('All'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All')),
                        DropdownMenuItem(value: 'Boys', child: Text('Boys')),
                        DropdownMenuItem(value: 'Girls', child: Text('Girls')),
                      ],
                      onChanged: (val) {
                        setState(() => _sectionFilter = val);
                        _loadStudents();
                      },
                    ),
                    const SizedBox(width: 16),
                    const Text('Group: '),
                    DropdownButton<String?>(
                      value: _groupFilter,
                      hint: const Text('All'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All')),
                        DropdownMenuItem(value: 'Biology', child: Text('Bio')),
                        DropdownMenuItem(value: 'Computer Science', child: Text('CS')),
                      ],
                      onChanged: (val) {
                        setState(() => _groupFilter = val);
                        _loadStudents();
                      },
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.picture_as_pdf, color: AppColors.danger),
                      onPressed: _exportStudentsPDF,
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.bolt, size: 16),
                      label: const Text('Bulk Promote 9th'),
                      style: AppStyles.flatButtonStyle(backgroundColor: AppColors.warning, paddingVertical: 8),
                      onPressed: _promoteAll9thTo10th,
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
        // Student List View
        Expanded(
          child: _students.isEmpty
              ? const Center(child: Text('No students found.'))
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final s = _students[index];
                    final hasReminder = _unpaidStudentIds.contains(s['id']);
                    return ListTile(
                      onTap: () => _showStudentDetailDialog(s),
                      title: Row(
                        children: [
                          Text('${s['name']} (Roll: ${s['roll_number']})'),
                          if (hasReminder) ...[
                            const SizedBox(width: 8),
                            const Tooltip(
                              message: 'July Fee Unpaid!',
                              child: Icon(Icons.flag, color: Colors.red, size: 18),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Text('Class ${s['class']} ${s['section']} — ${s['optional_group']} (${s['fee_category']})'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showAddStudentDialog(s)),
                          IconButton(icon: const Icon(Icons.delete, color: AppColors.danger), onPressed: () => _deleteStudent(s['id'])),
                        ],
                      ),
                    );
                  },
                ),
        )
      ],
    );
  }
}

// 3. Teacher & Permissions Management Screen
class AdminTeacherScreen extends StatefulWidget {
  const AdminTeacherScreen({super.key});

  @override
  State<AdminTeacherScreen> createState() => _AdminTeacherScreenState();
}

class _AdminTeacherScreenState extends State<AdminTeacherScreen> {
  List<Map<String, dynamic>> _teachers = [];
  
  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    final db = LocalDataService.instance;
    final all = await db.queryAll('teachers');
    setState(() {
      _teachers = all;
    });
  }

  void _showAddTeacherDialog([Map<String, dynamic>? teacher]) {
    final isEdit = teacher != null;
    final nameCtrl = TextEditingController(text: isEdit ? teacher['name'] : '');
    final mobileCtrl = TextEditingController(text: isEdit ? teacher['mobile_number'] : '');
    String subject = isEdit ? teacher['assigned_subject'] : 'Mathematics';
    String? profilePic = isEdit ? teacher['profile_picture'] : null;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Teacher Details' : 'Add New Teacher'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    buildProfileAvatar(profilePic, radius: 36),
                    TextButton.icon(
                      icon: const Icon(Icons.image),
                      label: const Text('Change Profile Picture'),
                      onPressed: () async {
                        final res = await showDialog<String>(
                          context: context,
                          builder: (context) => AvatarPickerDialog(currentAvatar: profilePic),
                        );
                        if (res != null) {
                          setDialogState(() {
                            profilePic = res;
                          });
                        }
                      },
                    ),
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Teacher Name')),
                    TextField(controller: mobileCtrl, decoration: const InputDecoration(labelText: 'Mobile Number')),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text('Assigned Subject: '),
                        DropdownButton<String>(
                          value: subject,
                          items: const [
                            DropdownMenuItem(value: 'Mathematics', child: Text('Mathematics')),
                            DropdownMenuItem(value: 'Chemistry', child: Text('Chemistry')),
                            DropdownMenuItem(value: 'English', child: Text('English')),
                            DropdownMenuItem(value: 'Physics', child: Text('Physics')),
                            DropdownMenuItem(value: 'Biology', child: Text('Biology')),
                            DropdownMenuItem(value: 'Computer Science', child: Text('Computer Science')),
                            DropdownMenuItem(value: 'Urdu', child: Text('Urdu')),
                          ],
                          onChanged: (val) => setDialogState(() => subject = val!),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    final db = LocalDataService.instance;
                    final Map<String, dynamic> data = {
                      'name': nameCtrl.text,
                      'mobile_number': mobileCtrl.text,
                      'assigned_subject': subject,
                      'profile_picture': profilePic,
                      'auth_user_id': isEdit ? teacher['auth_user_id'] : 'teacher-${mobileCtrl.text}',
                    };

                    if (isEdit) {
                      await db.update('teachers', data, where: 'id = ?', whereArgs: [teacher['id']]);
                    } else {
                      await db.insert('teachers', data);
                    }

                    Navigator.pop(context);
                    _loadTeachers();
                  },
                  child: const Text('Save Teacher'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSubjectAuthorizationDialog(Map<String, dynamic> teacher) async {
    final db = LocalDataService.instance;
    final allAuths = await db.queryAll('teacher_subject_authorization');
    final activeAuths = allAuths.where((a) => a['teacher_id'] == teacher['id'] && a['revoked_at'] == null).toList();

    String selectedSubject = 'Chemistry';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Authorize subjects for ${teacher['name']}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Active extra authorizations:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  activeAuths.isEmpty
                      ? const Text('None')
                      : Wrap(
                          spacing: 8,
                          children: activeAuths.map((auth) {
                            return Chip(
                              label: Text(auth['subject'] as String),
                              onDeleted: () async {
                                await db.update(
                                  'teacher_subject_authorization',
                                  {'revoked_at': DateTime.now().toIso8601String()},
                                  where: 'id = ?',
                                  whereArgs: [auth['id']],
                                );
                                final updated = await db.queryAll('teacher_subject_authorization');
                                setDialogState(() {
                                  activeAuths.clear();
                                  activeAuths.addAll(updated.where((a) => a['teacher_id'] == teacher['id'] && a['revoked_at'] == null));
                                });
                              },
                            );
                          }).toList(),
                        ),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text('Authorize additional subject:'),
                  Row(
                    children: [
                      DropdownButton<String>(
                        value: selectedSubject,
                        items: const [
                          DropdownMenuItem(value: 'Mathematics', child: Text('Mathematics')),
                          DropdownMenuItem(value: 'Chemistry', child: Text('Chemistry')),
                          DropdownMenuItem(value: 'English', child: Text('English')),
                          DropdownMenuItem(value: 'Physics', child: Text('Physics')),
                          DropdownMenuItem(value: 'Biology', child: Text('Biology')),
                          DropdownMenuItem(value: 'Computer Science', child: Text('Computer Science')),
                        ],
                        onChanged: (val) => setDialogState(() => selectedSubject = val!),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () async {
                          final Map<String, dynamic> newAuth = {
                            'teacher_id': teacher['id'],
                            'subject': selectedSubject,
                            'granted_by': 'admin',
                            'granted_at': DateTime.now().toIso8601String(),
                          };
                          await db.insert('teacher_subject_authorization', newAuth);
                          final updated = await db.queryAll('teacher_subject_authorization');
                          setDialogState(() {
                            activeAuths.clear();
                            activeAuths.addAll(updated.where((a) => a['teacher_id'] == teacher['id'] && a['revoked_at'] == null));
                          });
                        },
                        child: const Text('Grant'),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteTeacher(String id) async {
    await LocalDataService.instance.softDelete('teachers', where: 'id = ?', whereArgs: [id]);
    _loadTeachers();
  }

  void _showTeacherPerformanceSummary(Map<String, dynamic> teacher) async {
    final db = LocalDataService.instance;
    final tId = teacher['id'] as String;

    // Marks entry history
    final allMarks = await db.queryAll('marks');
    final teacherMarks = allMarks.where((m) => m['entered_by'] == tId).toList();
    final uniqueExams = teacherMarks.map((m) => m['exam_id'] as String).toSet();
    final testCount = uniqueExams.length;
    final totalMarksEntered = teacherMarks.length;

    // Salary history (June and July 2026 calculations)
    final salaryHistory = <Map<String, dynamic>>[];
    for (final month in ['June', 'July']) {
      final calc = await SalaryCalculator.calculate(month: month, year: 2026);
      final List<dynamic> breakdown = calc['breakdown'] ?? [];
      final tRow = breakdown.firstWhere((b) => b['id'] == tId, orElse: () => <String, dynamic>{});
      final double amt = tRow.isNotEmpty ? (tRow['salary'] as num).toDouble() : 0.0;
      salaryHistory.add({
        'period': '$month 2026',
        'amount': amt,
      });
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${teacher['name']} - Performance & Salary Summary'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Subject: ${teacher['assigned_subject']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                const Text('Marks Entry History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                const SizedBox(height: 6),
                _buildStatSummaryRow('Tests Entered', '$testCount tests'),
                _buildStatSummaryRow('Total Student Marks Saved', '$totalMarksEntered entries'),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                const Text('Salary History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                const SizedBox(height: 6),
                ...salaryHistory.map((s) => _buildStatSummaryRow(s['period'] as String, 'Rs. ${(s['amount'] as double).toStringAsFixed(0)}')),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatSummaryRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Teacher'),
              onPressed: () => _showAddTeacherDialog(),
            ),
          ),
        ),
        Expanded(
          child: _teachers.isEmpty
              ? const Center(child: Text('No teachers preloaded.'))
              : ListView.builder(
                  itemCount: _teachers.length,
                  itemBuilder: (context, index) {
                    final t = _teachers[index];
                    return ListTile(
                      onTap: () => _showTeacherPerformanceSummary(t),
                      leading: buildProfileAvatar(t['profile_picture'] as String?, radius: 24),
                      title: Text(t['name'] as String),
                      subtitle: Text('Mobile: ${t['mobile_number']} — Assigned: ${t['assigned_subject']}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.shield, color: Colors.teal), onPressed: () => _showSubjectAuthorizationDialog(t)),
                          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showAddTeacherDialog(t)),
                          IconButton(icon: const Icon(Icons.delete, color: AppColors.danger), onPressed: () => _deleteTeacher(t['id'])),
                        ],
                      ),
                    );
                  },
                ),
        )
      ],
    );
  }
}

// 4. Attendance Screen (Admin panel)
class AdminAttendanceScreen extends StatefulWidget {
  const AdminAttendanceScreen({super.key});

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  List<Map<String, dynamic>> _students = [];
  final Map<String, String> _attendanceMap = {}; // StudentId -> Status
  
  int _classFilter = 10;
  String _sectionFilter = 'Boys';
  final DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadStudentsAndAttendance();
  }

  Future<void> _loadStudentsAndAttendance() async {
    final db = LocalDataService.instance;
    final allStudents = await db.queryAll('students');
    final activeStudents = allStudents.where((s) => s['class'] == _classFilter && s['section'] == _sectionFilter).toList();
    
    // Load attendance for date
    final dateStr = _selectedDate.toIso8601String().split(' ')[0];
    final allAttendance = await db.queryAll('attendance');
    final todayAttendance = allAttendance.where((a) => a['date'] == dateStr).toList();
    
    _attendanceMap.clear();
    for (final s in activeStudents) {
      final record = todayAttendance.firstWhere((a) => a['student_id'] == s['id'], orElse: () => {});
      _attendanceMap[s['id']] = record.isNotEmpty ? (record['status'] as String) : 'Present';
    }

    setState(() {
      _students = activeStudents;
    });
  }

  void _saveAttendance() async {
    final db = LocalDataService.instance;
    final dateStr = _selectedDate.toIso8601String().split(' ')[0];
    final allAttendance = await db.queryAll('attendance');
    
    for (final entry in _attendanceMap.entries) {
      final studentId = entry.key;
      final status = entry.value;
      
      final record = allAttendance.firstWhere(
        (a) => a['student_id'] == studentId && a['date'] == dateStr,
        orElse: () => {},
      );

      if (record.isNotEmpty) {
        await db.update(
          'attendance',
          {
            'status': status,
            'marked_by': 'admin',
          },
          where: 'id = ?',
          whereArgs: [record['id']],
        );
      } else {
        await db.insert('attendance', {
          'student_id': studentId,
          'date': dateStr,
          'status': status,
          'marked_by': 'admin',
        });
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Attendance saved successfully.')),
    );
  }

  Future<void> _exportAttendancePDF() async {
    final dateStr = _selectedDate.toIso8601String().split(' ')[0];
    final rows = _students.map((s) => [
      s['roll_number'] as String,
      s['name'] as String,
      _attendanceMap[s['id']] ?? 'Present'
    ]).toList();

    await PDFService.instance.generateTableReport(
      reportTitle: 'Attendance Report (Class $_classFilter $_sectionFilter)',
      headers: ['Roll #', 'Student Name', 'Attendance Status ($dateStr)'],
      rows: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = _selectedDate.toIso8601String().split(' ')[0];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text('Class: '),
                DropdownButton<int>(
                  value: _classFilter,
                  items: const [
                    DropdownMenuItem(value: 9, child: Text('9th')),
                    DropdownMenuItem(value: 10, child: Text('10th')),
                  ],
                  onChanged: (val) {
                    setState(() => _classFilter = val!);
                    _loadStudentsAndAttendance();
                  },
                ),
                const SizedBox(width: 16),
                const Text('Section: '),
                DropdownButton<String>(
                  value: _sectionFilter,
                  items: const [
                    DropdownMenuItem(value: 'Boys', child: Text('Boys')),
                    DropdownMenuItem(value: 'Girls', child: Text('Girls')),
                  ],
                  onChanged: (val) {
                    setState(() => _sectionFilter = val!);
                    _loadStudentsAndAttendance();
                  },
                ),
                const SizedBox(width: 16),
                Text('Date: $dateStr'),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf, color: AppColors.danger),
                  onPressed: _exportAttendancePDF,
                )
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 4.0),
          child: Text(
            '💡 Swipe right for Present, swipe left for Absent',
            style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ),
        Expanded(
          child: _students.isEmpty
              ? const Center(child: Text('No students in this class/section.'))
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final s = _students[index];
                    final currentStatus = _attendanceMap[s['id']] ?? 'Present';
                    return Dismissible(
                      key: Key('${s['id']}_$currentStatus'),
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        color: Colors.green,
                        child: const Row(
                          children: [
                            Icon(Icons.check, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Present', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      secondaryBackground: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: Colors.red,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('Absent', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            SizedBox(width: 8),
                            Icon(Icons.close, color: Colors.white),
                          ],
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          setState(() {
                            _attendanceMap[s['id']] = 'Present';
                          });
                        } else if (direction == DismissDirection.endToStart) {
                          setState(() {
                            _attendanceMap[s['id']] = 'Absent';
                          });
                        }
                        return false; // Snap back so it remains in the list
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: currentStatus == 'Present'
                                ? Colors.green.withValues(alpha: 0.15)
                                : Colors.red.withValues(alpha: 0.15),
                            child: Icon(
                              currentStatus == 'Present' ? Icons.check_circle : Icons.cancel,
                              color: currentStatus == 'Present' ? Colors.green : Colors.red,
                            ),
                          ),
                          title: Text(
                            '${s['name']} (Roll: ${s['roll_number']})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('Class ${s['class']}th ${s['section']}'),
                          trailing: Text(
                            currentStatus,
                            style: TextStyle(
                              color: currentStatus == 'Present' ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveAttendance,
              child: const Text('Save Daily Attendance'),
            ),
          ),
        )
      ],
    );
  }
}

// 5. Fee Management Screen
class AdminFeeScreen extends StatefulWidget {
  const AdminFeeScreen({super.key});

  @override
  State<AdminFeeScreen> createState() => _AdminFeeScreenState();
}

class _AdminFeeScreenState extends State<AdminFeeScreen> {
  List<Map<String, dynamic>> _students = [];
  Map<String, Map<String, dynamic>> _feeStatusMap = {}; // StudentId -> {status, due, paid, feeId}

  String _monthFilter = 'July';
  int _yearFilter = 2026;

  @override
  void initState() {
    super.initState();
    _loadFeeDetails();
  }

  Future<void> _loadFeeDetails() async {
    final db = LocalDataService.instance;
    final allStudents = await db.queryAll('students');
    final allFees = await db.queryAll('fees');

    final monthlyFees = allFees.where((f) => f['month'] == _monthFilter && f['year'] == _yearFilter).toList();
    
    _feeStatusMap.clear();
    for (final s in allStudents) {
      final fRecord = monthlyFees.firstWhere((f) => f['student_id'] == s['id'], orElse: () => {});
      final double concession = (s['concession_amount'] as num?)?.toDouble() ?? 0.0;
      final double calculatedDue = 4000.0 - concession;
      
      if (fRecord.isNotEmpty) {
        _feeStatusMap[s['id']] = {
          'feeId': fRecord['id'],
          'status': fRecord['status'],
          'due': (fRecord['amount_due'] as num).toDouble(),
          'paid': (fRecord['amount_paid'] as num).toDouble(),
        };
      } else {
        _feeStatusMap[s['id']] = {
          'feeId': null,
          'status': calculatedDue == 0.0 ? 'Paid' : 'Unpaid',
          'due': calculatedDue,
          'paid': 0.0,
        };
      }
    }

    setState(() {
      _students = allStudents;
    });
  }

  void _markFeePaid(Map<String, dynamic> student) async {
    final db = LocalDataService.instance;
    final studentId = student['id'];
    final feeInfo = _feeStatusMap[studentId]!;
    final double due = feeInfo['due'];
    final feeId = feeInfo['feeId'];

    if (feeId != null) {
      await db.update(
        'fees',
        {
          'amount_paid': due,
          'status': 'Paid',
          'payment_date': DateTime.now().toIso8601String().split(' ')[0],
        },
        where: 'id = ?',
        whereArgs: [feeId],
      );
    } else {
      await db.insert('fees', {
        'student_id': studentId,
        'month': _monthFilter,
        'year': _yearFilter,
        'amount_due': due,
        'amount_paid': due,
        'status': 'Paid',
        'payment_date': DateTime.now().toIso8601String().split(' ')[0],
      });
    }

    _loadFeeDetails();
  }

  void _printReceipt(Map<String, dynamic> student) async {
    final info = _feeStatusMap[student['id']]!;
    await PDFService.instance.generateFeeReceipt(
      studentName: student['name'] as String,
      rollNumber: student['roll_number'] as String,
      studentClass: student['class'].toString(),
      section: student['section'] as String,
      month: _monthFilter,
      year: _yearFilter,
      amountDue: info['due'] as double,
      amountPaid: info['paid'] as double,
      status: info['status'] as String,
      paymentDate: DateTime.now().toIso8601String().split(' ')[0],
    );
  }

  Future<void> _exportDefaulterPDF() async {
    final rows = <List<String>>[];
    for (final s in _students) {
      final info = _feeStatusMap[s['id']]!;
      if (info['status'] != 'Paid') {
        rows.add([
          s['roll_number'] as String,
          s['name'] as String,
          s['parent_mobile'] as String,
          'Rs. ${(info['due'] - info['paid']).toStringAsFixed(0)}'
        ]);
      }
    }

    await PDFService.instance.generateTableReport(
      reportTitle: 'Fee Defaulters List - $_monthFilter $_yearFilter',
      headers: ['Roll #', 'Student Name', 'Parent Contact', 'Outstanding Amount'],
      rows: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              const Text('Month: '),
              DropdownButton<String>(
                value: _monthFilter,
                items: const [
                  DropdownMenuItem(value: 'June', child: Text('June')),
                  DropdownMenuItem(value: 'July', child: Text('July')),
                  DropdownMenuItem(value: 'August', child: Text('August')),
                ],
                onChanged: (val) {
                  setState(() => _monthFilter = val!);
                  _loadFeeDetails();
                },
              ),
              const SizedBox(width: 16),
              const Text('Year: '),
              DropdownButton<int>(
                value: _yearFilter,
                items: const [
                  DropdownMenuItem(value: 2026, child: Text('2026')),
                  DropdownMenuItem(value: 2027, child: Text('2027')),
                ],
                onChanged: (val) {
                  setState(() => _yearFilter = val!);
                  _loadFeeDetails();
                },
              ),
              const Spacer(),
              ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Defaulter List'),
                style: AppStyles.flatButtonStyle(backgroundColor: AppColors.danger, paddingVertical: 10),
                onPressed: _exportDefaulterPDF,
              )
            ],
          ),
        ),
        Expanded(
          child: _students.isEmpty
              ? const Center(child: Text('No student records to manage.'))
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final s = _students[index];
                    final info = _feeStatusMap[s['id']] ?? {'status': 'Unpaid', 'due': 4000.0, 'paid': 0.0};
                    final status = info['status'] as String;
                    final due = info['due'] as double;
                    final paid = info['paid'] as double;

                    return ListTile(
                      title: Text('${s['name']} (Roll: ${s['roll_number']})'),
                      subtitle: Text('Fee: Rs. ${due.toStringAsFixed(0)} — Paid: Rs. ${paid.toStringAsFixed(0)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          buildFeeStatusBadge(status),
                          const SizedBox(width: 8),
                          if (status != 'Paid')
                            ElevatedButton(
                              onPressed: () => _markFeePaid(s),
                              child: const Text('Mark Paid'),
                            ),
                          if (status == 'Paid')
                            IconButton(
                              icon: const Icon(Icons.print, color: Colors.blue),
                              onPressed: () => _printReceipt(s),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        )
      ],
    );
  }
}

// 6. Examination & Marks Screen
class AdminExamScreen extends StatefulWidget {
  const AdminExamScreen({super.key});

  @override
  State<AdminExamScreen> createState() => _AdminExamScreenState();
}

class _AdminExamScreenState extends State<AdminExamScreen> {
  List<Map<String, dynamic>> _exams = [];
  List<Map<String, dynamic>> _students = [];

  String? _selectedExamId;
  String _selectedSubject = 'Mathematics';
  final Map<String, TextEditingController> _marksCtrls = {};

  @override
  void initState() {
    super.initState();
    _loadExamsAndStudents();
  }

  Future<void> _loadExamsAndStudents() async {
    final db = LocalDataService.instance;
    final exams = await db.queryAll('exams');
    final students = await db.queryAll('students');

    setState(() {
      _exams = exams;
      _students = students;
      if (exams.isNotEmpty) {
        _selectedExamId = exams.first['id'] as String;
        _loadMarks();
      }
    });
  }

  Future<void> _loadMarks() async {
    if (_selectedExamId == null) return;
    final db = LocalDataService.instance;
    final allMarks = await db.queryAll('marks');
    final examMarks = allMarks.where((m) => m['exam_id'] == _selectedExamId && m['subject'] == _selectedSubject).toList();

    _marksCtrls.clear();
    for (final s in _students) {
      final mRecord = examMarks.firstWhere((m) => m['student_id'] == s['id'], orElse: () => {});
      _marksCtrls[s['id']] = TextEditingController(
        text: mRecord.isNotEmpty ? mRecord['marks_obtained'].toString() : '',
      );
    }
    setState(() {});
  }

  void _saveMarks() async {
    if (_selectedExamId == null) return;
    final db = LocalDataService.instance;
    final allMarks = await db.queryAll('marks');

    for (final s in _students) {
      final marksStr = _marksCtrls[s['id']]?.text ?? '';
      if (marksStr.isEmpty) continue;
      final double obtained = double.tryParse(marksStr) ?? 0.0;

      final mRecord = allMarks.firstWhere(
        (m) => m['exam_id'] == _selectedExamId && m['student_id'] == s['id'] && m['subject'] == _selectedSubject,
        orElse: () => {},
      );

      if (mRecord.isNotEmpty) {
        await db.update(
          'marks',
          {
            'marks_obtained': obtained,
            'total_marks': 100.0,
            'entered_by': 'admin',
          },
          where: 'id = ?',
          whereArgs: [mRecord['id']],
        );
      } else {
        await db.insert('marks', {
          'exam_id': _selectedExamId,
          'student_id': s['id'],
          'subject': _selectedSubject,
          'marks_obtained': obtained,
          'total_marks': 100.0,
          'entered_by': 'admin',
        });
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Marks saved successfully.')),
    );
  }

  void _showAddExamDialog() {
    final typeCtrl = TextEditingController(text: 'Weekly Test');
    final sessionCtrl = TextEditingController(text: '2026');
    final monthCtrl = TextEditingController(text: 'June');
    final weekCtrl = TextEditingController(text: '1');
    final nameCtrl = TextEditingController(text: 'Weekly Test June Week 1');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create New Exam Session'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: typeCtrl, decoration: const InputDecoration(labelText: 'Exam Type (Weekly, Monthly, Series)')),
              TextField(controller: sessionCtrl, decoration: const InputDecoration(labelText: 'Academic Session')),
              TextField(controller: monthCtrl, decoration: const InputDecoration(labelText: 'Month')),
              TextField(controller: weekCtrl, decoration: const InputDecoration(labelText: 'Week Number (Weekly only)')),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Exam Title')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final db = LocalDataService.instance;
                await db.insert('exams', {
                  'exam_type': typeCtrl.text,
                  'academic_session': sessionCtrl.text,
                  'month': monthCtrl.text,
                  'week_number': int.tryParse(weekCtrl.text) ?? 1,
                  'exam_name': nameCtrl.text,
                });
                Navigator.pop(context);
                _loadExamsAndStudents();
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _downloadResultCard(Map<String, dynamic> student) async {
    final db = LocalDataService.instance;
    final marks = await db.queryAll('marks');
    final studentMarks = marks.where((m) => m['student_id'] == student['id'] && m['exam_id'] == _selectedExamId).toList();
    
    final Map<String, Map<String, dynamic>> subjectMarksMap = {};
    double totalObtained = 0;
    double totalMax = 0;

    for (final m in studentMarks) {
      final sub = m['subject'] as String;
      final obt = (m['marks_obtained'] as num).toDouble();
      final tot = (m['total_marks'] as num).toDouble();
      subjectMarksMap[sub] = {'obtained': obt, 'total': tot};
      totalObtained += obt;
      totalMax += tot;
    }

    final exam = _exams.firstWhere((e) => e['id'] == _selectedExamId, orElse: () => {});
    final examName = exam.isNotEmpty ? exam['exam_name'] as String : 'General Exam';

    final double pct = totalMax > 0 ? (totalObtained / totalMax * 100) : 0.0;
    String grade = 'F';
    if (pct >= 90) grade = 'A+';
    else if (pct >= 80) grade = 'A';
    else if (pct >= 70) grade = 'B';
    else if (pct >= 60) grade = 'C';
    else if (pct >= 50) grade = 'D';

    await PDFService.instance.generateResultCard(
      studentName: student['name'] as String,
      rollNumber: student['roll_number'] as String,
      studentClass: student['class'].toString(),
      section: student['section'] as String,
      examName: examName,
      subjectMarks: subjectMarksMap,
      percentage: pct.toStringAsFixed(1),
      grade: grade,
      position: '1st',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  const Text('Exam: '),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedExamId,
                      items: _exams.map((e) {
                        return DropdownMenuItem(
                          value: e['id'] as String,
                          child: Text(e['exam_name'] as String),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedExamId = val);
                        _loadMarks();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _showAddExamDialog,
                    style: AppStyles.flatButtonStyle(backgroundColor: AppColors.primary, paddingVertical: 12),
                    child: const Text('+ NEW EXAM'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Subject: '),
                  DropdownButton<String>(
                    value: _selectedSubject,
                    items: const [
                      DropdownMenuItem(value: 'Mathematics', child: Text('Mathematics')),
                      DropdownMenuItem(value: 'Chemistry', child: Text('Chemistry')),
                      DropdownMenuItem(value: 'English', child: Text('English')),
                      DropdownMenuItem(value: 'Physics', child: Text('Physics')),
                      DropdownMenuItem(value: 'Biology', child: Text('Biology')),
                      DropdownMenuItem(value: 'Computer Science', child: Text('Computer Science')),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedSubject = val!);
                      _loadMarks();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _students.isEmpty || _selectedExamId == null
              ? const Center(child: Text('Add exams and students first.'))
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final s = _students[index];
                    final ctrl = _marksCtrls[s['id']];
                    return ListTile(
                      title: Text('${s['name']} (Roll: ${s['roll_number']})'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 80,
                            child: TextField(
                              controller: ctrl,
                              decoration: const InputDecoration(labelText: '/100'),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.picture_as_pdf, color: AppColors.danger),
                            onPressed: () => _downloadResultCard(s),
                          )
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveMarks,
              child: const Text('Save Subject Marks'),
            ),
          ),
        )
      ],
    );
  }
}

// 7. Salary Management Screen (Calculated dynamically)
class AdminSalaryScreen extends StatefulWidget {
  const AdminSalaryScreen({super.key});

  @override
  State<AdminSalaryScreen> createState() => _AdminSalaryScreenState();
}

class _AdminSalaryScreenState extends State<AdminSalaryScreen> {
  String _selectedMonth = 'July';
  int _selectedYear = 2026;
  
  double _totalCollection = 0.0;
  double _academyShare = 0.0;
  double _remainingPool = 0.0;

  List<Map<String, dynamic>> _salaryBreakdown = [];

  @override
  void initState() {
    super.initState();
    _calculateSalaries();
  }

  Future<void> _calculateSalaries() async {
    final data = await SalaryCalculator.calculate(
      month: _selectedMonth,
      year: _selectedYear,
    );

    setState(() {
      _totalCollection = data['totalCollection'];
      _academyShare = data['academyShare'];
      _remainingPool = data['remainingPool'];
      _salaryBreakdown = List<Map<String, dynamic>>.from(data['breakdown']);
    });
  }

  Future<void> _exportSalaryReport() async {
    final rows = _salaryBreakdown.map((s) => [
      s['name'] as String,
      s['subject'] as String,
      'Rs. ${(s['salary'] as double).toStringAsFixed(0)}'
    ]).toList();

    await PDFService.instance.generateTableReport(
      reportTitle: 'Teacher Salaries Breakdown - $_selectedMonth $_selectedYear',
      headers: ['Teacher Name', 'Subject', 'Net Salary Share'],
      rows: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Period: '),
              DropdownButton<String>(
                value: _selectedMonth,
                items: const [
                  DropdownMenuItem(value: 'June', child: Text('June')),
                  DropdownMenuItem(value: 'July', child: Text('July')),
                ],
                onChanged: (val) {
                  setState(() => _selectedMonth = val!);
                  _calculateSalaries();
                },
              ),
              const SizedBox(width: 10),
              DropdownButton<int>(
                value: _selectedYear,
                items: const [
                  DropdownMenuItem(value: 2026, child: Text('2026')),
                ],
                onChanged: (val) {
                  setState(() => _selectedYear = val!);
                  _calculateSalaries();
                },
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.picture_as_pdf, color: AppColors.danger),
                onPressed: _exportSalaryReport,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Financial cards
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppStyles.flatCardDecoration(context),
            child: Column(
              children: [
                _buildRow('Total Fee Collection', 'Rs. ${_totalCollection.toStringAsFixed(0)}'),
                const Divider(),
                _buildRow('Academy Share (33%)', 'Rs. ${_academyShare.toStringAsFixed(0)}'),
                const Divider(),
                _buildRow('Teacher Shared Pool (67%)', 'Rs. ${_remainingPool.toStringAsFixed(0)}'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Teacher Salary Shares', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _salaryBreakdown.length,
            itemBuilder: (context, index) {
              final s = _salaryBreakdown[index];
              return ListTile(
                title: Text(s['name'] as String),
                subtitle: Text(s['subject'] as String),
                trailing: Text('Rs. ${(s['salary'] as double).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success)),
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}

// 8. Expense Management Screen
class AdminExpenseScreen extends StatefulWidget {
  const AdminExpenseScreen({super.key});

  @override
  State<AdminExpenseScreen> createState() => _AdminExpenseScreenState();
}

class _AdminExpenseScreenState extends State<AdminExpenseScreen> {
  List<Map<String, dynamic>> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final db = LocalDataService.instance;
    final all = await db.queryAll('expenses');
    setState(() {
      _expenses = all;
    });
  }

  void _showAddExpenseDialog([Map<String, dynamic>? expense]) {
    final isEdit = expense != null;
    final titleCtrl = TextEditingController(text: isEdit ? expense['title'] : '');
    final amountCtrl = TextEditingController(text: isEdit ? expense['amount'].toString() : '');
    final categoryCtrl = TextEditingController(text: isEdit ? expense['category'] : 'Rent');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEdit ? 'Edit Expense Details' : 'Add New Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Expense Description')),
              TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Amount (Rs.)'), keyboardType: TextInputType.number),
              TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category (e.g. Rent, Bills, Stationery)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final db = LocalDataService.instance;
                final Map<String, dynamic> data = {
                  'title': titleCtrl.text,
                  'amount': double.tryParse(amountCtrl.text) ?? 0.0,
                  'category': categoryCtrl.text,
                  'date': DateTime.now().toIso8601String().split(' ')[0],
                  'added_by': 'admin',
                };

                if (isEdit) {
                  await db.update('expenses', data, where: 'id = ?', whereArgs: [expense['id']]);
                } else {
                  await db.insert('expenses', data);
                }

                Navigator.pop(context);
                _loadExpenses();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteExpense(String id) async {
    await LocalDataService.instance.softDelete('expenses', where: 'id = ?', whereArgs: [id]);
    _loadExpenses();
  }

  Future<void> _exportExpensesPDF() async {
    final rows = _expenses.map((e) => [
      e['date'] as String,
      e['title'] as String,
      e['category'] as String,
      'Rs. ${(e['amount'] as double).toStringAsFixed(0)}'
    ]).toList();

    await PDFService.instance.generateTableReport(
      reportTitle: 'Academy Expenses Log',
      headers: ['Date', 'Description', 'Category', 'Amount'],
      rows: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.picture_as_pdf, color: AppColors.danger),
                onPressed: _exportExpensesPDF,
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Expense'),
                onPressed: () => _showAddExpenseDialog(),
              ),
            ],
          ),
        ),
        Expanded(
          child: _expenses.isEmpty
              ? const Center(child: Text('No expenses recorded.'))
              : ListView.builder(
                  itemCount: _expenses.length,
                  itemBuilder: (context, index) {
                    final e = _expenses[index];
                    return ListTile(
                      title: Text(e['title'] as String),
                      subtitle: Text('Category: ${e['category']} — Date: ${e['date']}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Rs. ${(e['amount'] as double).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.danger)),
                          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showAddExpenseDialog(e)),
                          IconButton(icon: const Icon(Icons.delete, color: AppColors.danger), onPressed: () => _deleteExpense(e['id'])),
                        ],
                      ),
                    );
                  },
                ),
        )
      ],
    );
  }
}

// 9. Admin Profile Screen
class AdminProfileScreen extends StatefulWidget {
  final VoidCallback onProfileUpdated;
  const AdminProfileScreen({super.key, required this.onProfileUpdated});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  
  String? _profilePic;
  String? _dbPassword;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final auth = context.read<AuthProvider>();
    final admins = await LocalDataService.instance.queryAll('admins');
    final activeAdmin = admins.firstWhere((a) => a['id'] == auth.userId, orElse: () => {});
    if (activeAdmin.isNotEmpty) {
      _nameCtrl.text = activeAdmin['name'] ?? activeAdmin['username'] ?? '';
      _usernameCtrl.text = activeAdmin['username'] ?? '';
      _dbPassword = activeAdmin['password'] ?? 'admin123';
      _profilePic = activeAdmin['profile_picture'] as String?;
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 300, maxHeight: 300);
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _profilePic = base64Encode(bytes);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_currentPasswordCtrl.text.isNotEmpty || _newPasswordCtrl.text.isNotEmpty) {
      if (_currentPasswordCtrl.text != _dbPassword) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Current password confirmation failed.'), backgroundColor: Colors.red),
        );
        return;
      }
      if (_newPasswordCtrl.text != _confirmPasswordCtrl.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('New passwords do not match.'), backgroundColor: Colors.red),
        );
        return;
      }
    }

    final auth = context.read<AuthProvider>();
    final db = LocalDataService.instance;
    final Map<String, dynamic> updateData = {
      'name': _nameCtrl.text,
      'username': _usernameCtrl.text,
      'profile_picture': _profilePic,
    };
    if (_newPasswordCtrl.text.isNotEmpty) {
      updateData['password'] = _newPasswordCtrl.text;
    }

    await db.update('admins', updateData, where: 'id = ?', whereArgs: [auth.userId]);
    widget.onProfileUpdated();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Admin profile saved successfully!'), backgroundColor: Colors.green),
    );
    
    _currentPasswordCtrl.clear();
    _newPasswordCtrl.clear();
    _confirmPasswordCtrl.clear();
    _loadProfileData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                  buildProfileAvatar(_profilePic, name: _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'Admin', radius: 50),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _pickImage,
              child: const Text('Pick Photo from Gallery'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person)),
              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _usernameCtrl,
              decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.alternate_email)),
              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Change Password (Optional)',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _currentPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current Password', prefixIcon: Icon(Icons.lock_outline)),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _newPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock)),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _confirmPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm New Password', prefixIcon: Icon(Icons.lock_clock)),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('SAVE CHANGES', style: TextStyle(fontWeight: FontWeight.bold)),
                style: AppStyles.flatButtonStyle(backgroundColor: AppColors.primary),
                onPressed: _saveProfile,
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ---------------- TEACHER PORTAL ----------------
class TeacherPortal extends StatefulWidget {
  const TeacherPortal({super.key});

  @override
  State<TeacherPortal> createState() => _TeacherPortalState();
}

class _TeacherPortalState extends State<TeacherPortal> {
  int _currentIndex = 0;
  String? _profilePic;
  String _teacherSubject = '';

  @override
  void initState() {
    super.initState();
    _loadTeacherProfile();
  }

  Future<void> _loadTeacherProfile() async {
    final auth = context.read<AuthProvider>();
    final teachers = await LocalDataService.instance.queryAll('teachers');
    final activeTeacher = teachers.firstWhere((t) => t['id'] == auth.userId, orElse: () => {});
    if (activeTeacher.isNotEmpty && mounted) {
      setState(() {
        _profilePic = activeTeacher['profile_picture'] as String?;
        _teacherSubject = activeTeacher['assigned_subject'] as String? ?? '';
      });
      // Sync names to AuthProvider so Drawer and AppBar update immediately!
      await auth.refreshSession(activeTeacher['name'] as String, activeTeacher['mobile_number'] as String);
    }
  }

  Widget _getPortalScreen(int index) {
    switch (index) {
      case 0: return const TeacherDashboardScreen();
      case 1: return const TeacherAttendanceScreen();
      case 2: return const TeacherMarksScreen();
      case 3: return const TeacherSalarySlipScreen();
      case 4: return TeacherProfileScreen(onProfileUpdated: _loadTeacherProfile);
      default: return const TeacherDashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, Color(0xFF1E88E5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        title: const Text(
          'ESA TEACHER PORTAL',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          InkWell(
            onTap: () {
              setState(() {
                _currentIndex = 4; // Edit Profile Index
              });
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              child: Row(
                children: [
                  Text(
                    auth.name ?? 'Teacher',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  buildProfileAvatar(
                    _profilePic,
                    name: auth.name ?? 'Teacher',
                    radius: 18,
                    ringColor: Colors.blue, // Blue Ring border for Teacher
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, Color(0xFF1E88E5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    buildProfileAvatar(
                      _profilePic,
                      name: auth.name ?? 'Teacher',
                      radius: 30,
                      ringColor: Colors.blue, // Blue Ring border for Teacher
                    ),
                    const SizedBox(height: 10),
                    Text(
                      auth.name ?? 'Teacher',
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _teacherSubject.isNotEmpty ? 'Subject: $_teacherSubject' : 'Teacher Portal',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerItem(0, Icons.dashboard, 'Dashboard'),
                  _drawerItem(1, Icons.how_to_reg, 'Mark Attendance'),
                  _drawerItem(2, Icons.assignment, 'Enter Marks'),
                  const Divider(),
                  _drawerItem(3, Icons.monetization_on, 'My Salary Slip'),
                  _drawerItem(4, Icons.person_outline, 'Edit Profile'),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.danger),
                    title: const Text('Logout', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
                    onTap: () async {
                      Navigator.pop(context);
                      await auth.logout();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: FadeInSlideWidget(
        key: ValueKey<int>(_currentIndex),
        child: _getPortalScreen(_currentIndex),
      ),
      bottomNavigationBar: _currentIndex <= 2
          ? BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: Colors.grey,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                BottomNavigationBarItem(icon: Icon(Icons.how_to_reg), label: 'Attendance'),
                BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Marks'),
              ],
            )
          : null,
    );
  }

  Widget _drawerItem(int index, IconData icon, String title) {
    final isSelected = _currentIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.primary : Colors.grey),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppColors.primary : null,
        ),
      ),
      selected: isSelected,
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _currentIndex = index;
        });
      },
    );
  }
}

// ---------------- TEACHER SCREEN SUB-WIDGETS ----------------

// 1. Teacher Dashboard
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  String _subject = '';
  int _studentsCount = 0;
  double _expectedSalary = 0.0;
  List<Map<String, dynamic>> _announcements = [];
  List<Map<String, dynamic>> _examSchedules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTeacherStats();
  }

  Future<void> _loadTeacherStats() async {
    final auth = context.read<AuthProvider>();
    final db = LocalDataService.instance;

    final teachers = await db.queryAll('teachers');
    final activeTeacher = teachers.firstWhere((t) => t['id'] == auth.userId, orElse: () => {});
    
    if (activeTeacher.isNotEmpty) {
      _subject = activeTeacher['assigned_subject'] as String;

      final students = await db.queryAll('students');
      if (_subject == 'Biology') {
        _studentsCount = students.where((s) => s['optional_group'] == 'Biology').length;
      } else if (_subject == 'Computer Science') {
        _studentsCount = students.where((s) => s['optional_group'] == 'Computer Science').length;
      } else {
        _studentsCount = students.length;
      }

      // Dynamic expected salary share (from June/July collection) using unified SalaryCalculator
      final salaryData = await SalaryCalculator.calculate(month: 'July', year: 2026);
      final List<dynamic> breakdown = salaryData['breakdown'] ?? [];
      final tRow = breakdown.firstWhere((b) => b['id'] == auth.userId, orElse: () => <String, dynamic>{});
      if (tRow.isNotEmpty) {
        _expectedSalary = (tRow['salary'] as num).toDouble();
      } else {
        _expectedSalary = 0.0;
      }
    }

    _announcements = await db.queryAll('announcements');
    _examSchedules = await db.queryAll('exam_schedules');

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome, ${context.watch<AuthProvider>().name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          
          // Announcements Banner
          if (_announcements.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.campaign, color: Colors.orange, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Latest Announcement',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _announcements.last['content'] as String,
                          style: const TextStyle(color: Colors.black87, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: MediaQuery.of(context).size.width > 600 ? 1.6 : 2.8,
            children: [
              _buildStatsCard('Assigned Subject', _subject, Icons.book, AppColors.primary),
              _buildStatsCard('Total Students', '$_studentsCount', Icons.people_outline, AppColors.secondary),
              _buildStatsCard('Expected Salary (July)', 'Rs. ${_expectedSalary.toStringAsFixed(0)}', Icons.payments, AppColors.success),
            ],
          ),
          
          const SizedBox(height: 24),
          const Text('Upcoming Exam Schedules', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _examSchedules.isEmpty
              ? const Text('No exams scheduled yet.', style: TextStyle(color: Colors.grey, fontSize: 13))
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _examSchedules.length,
                  itemBuilder: (context, index) {
                    final e = _examSchedules[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: const Icon(Icons.date_range, color: AppColors.primary),
                        title: Text('${e['exam_type']} Exam: ${e['subject'] ?? 'All Subjects'}'),
                        subtitle: Text('Scheduled Date: ${e['exam_date']}'),
                        trailing: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: Text(
                            (e['total_marks'] ?? 50.0).toStringAsFixed(0),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(String title, String val, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 5,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 18),
                    ),
                  ],
                ),
                Text(
                  val,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 2. Teacher Daily Attendance marking (Same day only edits)
class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  State<TeacherAttendanceScreen> createState() => _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  List<Map<String, dynamic>> _students = [];
  final Map<String, String> _attendanceMap = {};
  
  int _classFilter = 10;
  String _sectionFilter = 'Boys';
  final DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadStudentsAndAttendance();
  }

  Future<void> _loadStudentsAndAttendance() async {
    final db = LocalDataService.instance;
    final allStudents = await db.queryAll('students');
    final activeStudents = allStudents.where((s) => s['class'] == _classFilter && s['section'] == _sectionFilter).toList();
    
    final dateStr = _selectedDate.toIso8601String().split(' ')[0];
    final allAttendance = await db.queryAll('attendance');
    final todayAttendance = allAttendance.where((a) => a['date'] == dateStr).toList();
    
    _attendanceMap.clear();
    for (final s in activeStudents) {
      final record = todayAttendance.firstWhere((a) => a['student_id'] == s['id'], orElse: () => {});
      _attendanceMap[s['id']] = record.isNotEmpty ? (record['status'] as String) : 'Present';
    }

    setState(() {
      _students = activeStudents;
    });
  }

  void _saveAttendance() async {
    final auth = context.read<AuthProvider>();
    final db = LocalDataService.instance;
    final dateStr = _selectedDate.toIso8601String().split(' ')[0];
    final allAttendance = await db.queryAll('attendance');
    
    for (final entry in _attendanceMap.entries) {
      final studentId = entry.key;
      final status = entry.value;
      
      final record = allAttendance.firstWhere(
        (a) => a['student_id'] == studentId && a['date'] == dateStr,
        orElse: () => {},
      );

      if (record.isNotEmpty) {
        await db.update(
          'attendance',
          {
            'status': status,
            'marked_by': auth.userId,
          },
          where: 'id = ?',
          whereArgs: [record['id']],
        );
      } else {
        await db.insert('attendance', {
          'student_id': studentId,
          'date': dateStr,
          'status': status,
          'marked_by': auth.userId,
        });
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Attendance saved successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              const Text('Class: '),
              DropdownButton<int>(
                value: _classFilter,
                items: const [
                  DropdownMenuItem(value: 9, child: Text('9th')),
                  DropdownMenuItem(value: 10, child: Text('10th')),
                ],
                onChanged: (val) {
                  setState(() => _classFilter = val!);
                  _loadStudentsAndAttendance();
                },
              ),
              const SizedBox(width: 16),
              const Text('Section: '),
              DropdownButton<String>(
                value: _sectionFilter,
                items: const [
                  DropdownMenuItem(value: 'Boys', child: Text('Boys')),
                  DropdownMenuItem(value: 'Girls', child: Text('Girls')),
                ],
                onChanged: (val) {
                  setState(() => _sectionFilter = val!);
                  _loadStudentsAndAttendance();
                },
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 4.0),
          child: Text(
            '💡 Swipe right for Present, swipe left for Absent',
            style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ),
        Expanded(
          child: _students.isEmpty
              ? const Center(child: Text('No students.'))
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final s = _students[index];
                    final currentStatus = _attendanceMap[s['id']] ?? 'Present';
                    return Dismissible(
                      key: Key('${s['id']}_$currentStatus'),
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        color: Colors.green,
                        child: const Row(
                          children: [
                            Icon(Icons.check, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Present', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      secondaryBackground: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: Colors.red,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('Absent', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            SizedBox(width: 8),
                            Icon(Icons.close, color: Colors.white),
                          ],
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          setState(() {
                            _attendanceMap[s['id']] = 'Present';
                          });
                        } else if (direction == DismissDirection.endToStart) {
                          setState(() {
                            _attendanceMap[s['id']] = 'Absent';
                          });
                        }
                        return false; // Snap back so it remains in the list
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: currentStatus == 'Present'
                                ? Colors.green.withValues(alpha: 0.15)
                                : Colors.red.withValues(alpha: 0.15),
                            child: Icon(
                              currentStatus == 'Present' ? Icons.check_circle : Icons.cancel,
                              color: currentStatus == 'Present' ? Colors.green : Colors.red,
                            ),
                          ),
                          title: Text(
                            '${s['name']} (Roll: ${s['roll_number']})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('Class ${s['class']}th ${s['section']}'),
                          trailing: Text(
                            currentStatus,
                            style: TextStyle(
                              color: currentStatus == 'Present' ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveAttendance,
              child: const Text('Save Daily Attendance'),
            ),
          ),
        )
      ],
    );
  }
}

// 3. Teacher Marks Entry Screen (Authorized subjects only)
class TeacherMarksScreen extends StatefulWidget {
  const TeacherMarksScreen({super.key});

  @override
  State<TeacherMarksScreen> createState() => _TeacherMarksScreenState();
}

class _TeacherMarksScreenState extends State<TeacherMarksScreen> {
  List<Map<String, dynamic>> _exams = [];
  List<Map<String, dynamic>> _students = [];
  List<String> _authorizedSubjects = [];

  String? _selectedExamId;
  String _selectedSubject = 'Mathematics';
  final Map<String, TextEditingController> _marksCtrls = {};

  @override
  void initState() {
    super.initState();
    _loadTeacherSubjectsAndExams();
  }

  Future<void> _loadTeacherSubjectsAndExams() async {
    final auth = context.read<AuthProvider>();
    final db = LocalDataService.instance;

    // Load teacher primary subject
    final teachers = await db.queryAll('teachers');
    final activeTeacher = teachers.firstWhere((t) => t['id'] == auth.userId, orElse: () => {});
    
    _authorizedSubjects.clear();
    if (activeTeacher.isNotEmpty) {
      _authorizedSubjects.add(activeTeacher['assigned_subject'] as String);
    }

    // Load additional authorized subjects
    final auths = await db.queryAll('teacher_subject_authorization');
    final extraAuths = auths.where((a) => a['teacher_id'] == auth.userId && a['revoked_at'] == null).toList();
    for (final a in extraAuths) {
      final sub = a['subject'] as String;
      if (!_authorizedSubjects.contains(sub)) {
        _authorizedSubjects.add(sub);
      }
    }

    if (_authorizedSubjects.isNotEmpty) {
      _selectedSubject = _authorizedSubjects.first;
    }

    final exams = await db.queryAll('exams');
    final students = await db.queryAll('students');

    setState(() {
      _exams = exams;
      _students = students;
      if (exams.isNotEmpty) {
        _selectedExamId = exams.first['id'] as String;
        _loadMarks();
      }
    });
  }

  Future<void> _loadMarks() async {
    if (_selectedExamId == null) return;
    final db = LocalDataService.instance;
    final allMarks = await db.queryAll('marks');
    final examMarks = allMarks.where((m) => m['exam_id'] == _selectedExamId && m['subject'] == _selectedSubject).toList();

    _marksCtrls.clear();
    for (final s in _students) {
      final mRecord = examMarks.firstWhere((m) => m['student_id'] == s['id'], orElse: () => {});
      _marksCtrls[s['id']] = TextEditingController(
        text: mRecord.isNotEmpty ? mRecord['marks_obtained'].toString() : '',
      );
    }
    setState(() {});
  }

  void _saveMarks() async {
    if (_selectedExamId == null) return;
    final auth = context.read<AuthProvider>();
    final db = LocalDataService.instance;
    final allMarks = await db.queryAll('marks');

    for (final s in _students) {
      final marksStr = _marksCtrls[s['id']]?.text ?? '';
      if (marksStr.isEmpty) continue;
      final double obtained = double.tryParse(marksStr) ?? 0.0;

      final mRecord = allMarks.firstWhere(
        (m) => m['exam_id'] == _selectedExamId && m['student_id'] == s['id'] && m['subject'] == _selectedSubject,
        orElse: () => {},
      );

      if (mRecord.isNotEmpty) {
        await db.update(
          'marks',
          {
            'marks_obtained': obtained,
            'total_marks': 100.0,
            'entered_by': auth.userId,
          },
          where: 'id = ?',
          whereArgs: [mRecord['id']],
        );
      } else {
        await db.insert('marks', {
          'exam_id': _selectedExamId,
          'student_id': s['id'],
          'subject': _selectedSubject,
          'marks_obtained': obtained,
          'total_marks': 100.0,
          'entered_by': auth.userId,
        });
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Marks saved successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  const Text('Exam: '),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedExamId,
                      items: _exams.map((e) {
                        return DropdownMenuItem(
                          value: e['id'] as String,
                          child: Text(e['exam_name'] as String),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedExamId = val);
                        _loadMarks();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Subject: '),
                  _authorizedSubjects.isEmpty
                      ? const Text('No authorized subjects.')
                      : DropdownButton<String>(
                          value: _selectedSubject,
                          items: _authorizedSubjects.map((sub) {
                            return DropdownMenuItem(value: sub, child: Text(sub));
                          }).toList(),
                          onChanged: (val) {
                            setState(() => _selectedSubject = val!);
                            _loadMarks();
                          },
                        ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _students.isEmpty || _selectedExamId == null
              ? const Center(child: Text('Exams or students missing.'))
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final s = _students[index];
                    final ctrl = _marksCtrls[s['id']];
                    return ListTile(
                      title: Text('${s['name']} (Roll: ${s['roll_number']})'),
                      trailing: SizedBox(
                        width: 80,
                        child: TextField(
                          controller: ctrl,
                          decoration: const InputDecoration(labelText: '/100'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveMarks,
              child: const Text('Save Marks Entry'),
            ),
          ),
        )
      ],
    );
  }
}

// 4. Teacher Salary Slip tab
class TeacherSalarySlipScreen extends StatefulWidget {
  const TeacherSalarySlipScreen({super.key});

  @override
  State<TeacherSalarySlipScreen> createState() => _TeacherSalarySlipScreenState();
}

class _TeacherSalarySlipScreenState extends State<TeacherSalarySlipScreen> {
  String _month = 'July';
  int _year = 2026;
  
  double _totalCollection = 0.0;
  double _academyShare = 0.0;
  double _remainingPool = 0.0;
  double _salaryAmount = 0.0;
  String _subject = '';

  @override
  void initState() {
    super.initState();
    _loadSlip();
  }

  Future<void> _loadSlip() async {
    final auth = context.read<AuthProvider>();
    final db = LocalDataService.instance;

    final teachers = await db.queryAll('teachers');
    final activeTeacher = teachers.firstWhere((t) => t['id'] == auth.userId, orElse: () => {});
    
    if (activeTeacher.isNotEmpty) {
      _subject = activeTeacher['assigned_subject'] as String;

      final data = await SalaryCalculator.calculate(month: _month, year: _year);
      _totalCollection = data['totalCollection'];
      _academyShare = data['academyShare'];
      _remainingPool = data['remainingPool'];

      final List<dynamic> breakdown = data['breakdown'] ?? [];
      final tRow = breakdown.firstWhere((b) => b['id'] == auth.userId, orElse: () => <String, dynamic>{});
      _salaryAmount = tRow.isNotEmpty ? (tRow['salary'] as num).toDouble() : 0.0;
    }

    setState(() {});
  }

  void _downloadSalarySlip() async {
    await PDFService.instance.generateSalarySlip(
      teacherName: context.read<AuthProvider>().name ?? 'Teacher',
      month: _month,
      year: _year,
      assignedSubject: _subject,
      totalFeeCollection: _totalCollection,
      academyShare: _academyShare,
      remainingPool: _remainingPool,
      salaryAmount: _salaryAmount,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Period: '),
              DropdownButton<String>(
                value: _month,
                items: const [
                  DropdownMenuItem(value: 'June', child: Text('June')),
                  DropdownMenuItem(value: 'July', child: Text('July')),
                ],
                onChanged: (val) {
                  setState(() => _month = val!);
                  _loadSlip();
                },
              ),
              const SizedBox(width: 10),
              DropdownButton<int>(
                value: _year,
                items: const [
                  DropdownMenuItem(value: 2026, child: Text('2026')),
                ],
                onChanged: (val) {
                  setState(() => _year = val!);
                  _loadSlip();
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppStyles.flatCardDecoration(context),
            child: Column(
              children: [
                _buildRow('Subject Pool Share', _subject),
                const Divider(),
                _buildRow('Calculated Net Salary', 'Rs. ${_salaryAmount.toStringAsFixed(0)}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Download Salary Slip'),
              onPressed: _downloadSalarySlip,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}

// 5. Teacher Profile Screen
class TeacherProfileScreen extends StatefulWidget {
  final VoidCallback onProfileUpdated;
  const TeacherProfileScreen({super.key, required this.onProfileUpdated});

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  String? _profilePic;
  String? _dbPassword;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final auth = context.read<AuthProvider>();
    final teachers = await LocalDataService.instance.queryAll('teachers');
    final activeTeacher = teachers.firstWhere((t) => t['id'] == auth.userId, orElse: () => {});
    if (activeTeacher.isNotEmpty) {
      _nameCtrl.text = activeTeacher['name'] ?? '';
      _mobileCtrl.text = activeTeacher['mobile_number'] ?? '';
      _dbPassword = activeTeacher['password'] ?? 'teacher123';
      _profilePic = activeTeacher['profile_picture'] as String?;
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 300, maxHeight: 300);
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _profilePic = base64Encode(bytes);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_currentPasswordCtrl.text.isNotEmpty || _newPasswordCtrl.text.isNotEmpty) {
      if (_currentPasswordCtrl.text != _dbPassword) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Current password confirmation failed.'), backgroundColor: Colors.red),
        );
        return;
      }
      if (_newPasswordCtrl.text != _confirmPasswordCtrl.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('New passwords do not match.'), backgroundColor: Colors.red),
        );
        return;
      }
    }

    final auth = context.read<AuthProvider>();
    final db = LocalDataService.instance;
    final Map<String, dynamic> updateData = {
      'name': _nameCtrl.text,
      'mobile_number': _mobileCtrl.text,
      'profile_picture': _profilePic,
    };
    if (_newPasswordCtrl.text.isNotEmpty) {
      updateData['password'] = _newPasswordCtrl.text;
    }

    await db.update('teachers', updateData, where: 'id = ?', whereArgs: [auth.userId]);
    widget.onProfileUpdated();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved successfully!'), backgroundColor: Colors.green),
    );

    _currentPasswordCtrl.clear();
    _newPasswordCtrl.clear();
    _confirmPasswordCtrl.clear();
    _loadProfileData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                  buildProfileAvatar(_profilePic, name: _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'Teacher', radius: 50),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _pickImage,
              child: const Text('Pick Photo from Gallery'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person)),
              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _mobileCtrl,
              decoration: const InputDecoration(labelText: 'Mobile Number', prefixIcon: Icon(Icons.phone)),
              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Change Password (Optional)',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _currentPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current Password', prefixIcon: Icon(Icons.lock_outline)),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _newPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock)),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _confirmPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm New Password', prefixIcon: Icon(Icons.lock_clock)),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('SAVE CHANGES', style: TextStyle(fontWeight: FontWeight.bold)),
                style: AppStyles.flatButtonStyle(backgroundColor: AppColors.primary),
                onPressed: _saveProfile,
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ---------------- NEW SUPPORTING WIDGETS & ENGINE ----------------

class SalaryCalculator {
  static Future<Map<String, dynamic>> calculate({
    required String month,
    required int year,
  }) async {
    final db = LocalDataService.instance;
    final allFees = await db.queryAll('fees');
    final activeStudents = await db.queryAll('students');
    final teachers = await db.queryAll('teachers');

    final paidFees = allFees.where((f) => 
      f['month'] == month && 
      f['year'] == year && 
      f['status'] == 'Paid'
    ).toList();

    final double totalCollection = paidFees.fold(0.0, (sum, f) => sum + (f['amount_paid'] as num).toDouble());
    
    final settings = db.getSalarySettings();
    final double academySharePct = (settings['academy_share_pct'] as num).toDouble();
    final double teachingPoolPct = (settings['teaching_pool_pct'] as num).toDouble();
    final Map<String, dynamic> teacherShares = settings['teacher_shares'] ?? {};
    final bool overrideSubjectRatios = settings['override_subject_ratios'] ?? false;
    final double bioShareOverride = (settings['bio_share_override'] as num?)?.toDouble() ?? 0.0;
    final double csShareOverride = (settings['cs_share_override'] as num?)?.toDouble() ?? 0.0;

    final double academyShare = (academySharePct / 100) * totalCollection;
    final double remainingPool = (teachingPoolPct / 100) * totalCollection;

    final int totalStudents = activeStudents.length;
    final int bioStudents = activeStudents.where((s) => s['optional_group'] == 'Biology').length;
    final int csStudents = activeStudents.where((s) => s['optional_group'] == 'Computer Science').length;

    final int totalCompulsoryEnrollments = totalStudents * 5;
    final int totalEnrollments = totalCompulsoryEnrollments + bioStudents + csStudents;

    final List<Map<String, dynamic>> breakdown = [];

    if (totalEnrollments > 0 && remainingPool > 0) {
      for (final t in teachers) {
        final String tId = t['id'] as String;
        final sub = t['assigned_subject'] as String;
        double shareAmt = 0.0;

        if (teacherShares.containsKey(tId) && teacherShares[tId] != null && teacherShares[tId].toString().isNotEmpty) {
          final double manualPct = double.tryParse(teacherShares[tId].toString()) ?? 0.0;
          shareAmt = (manualPct / 100) * remainingPool;
        } else {
          if (sub == 'Biology') {
            if (overrideSubjectRatios) {
              shareAmt = (bioShareOverride / 100) * remainingPool;
            } else {
              shareAmt = (bioStudents / totalEnrollments) * remainingPool;
            }
          } else if (sub == 'Computer Science') {
            if (overrideSubjectRatios) {
              shareAmt = (csShareOverride / 100) * remainingPool;
            } else {
              shareAmt = (csStudents / totalEnrollments) * remainingPool;
            }
          } else {
            shareAmt = (totalStudents / totalEnrollments) * remainingPool;
          }
        }

        breakdown.add({
          'id': tId,
          'name': t['name'],
          'subject': sub,
          'salary': shareAmt,
        });
      }
    }

    return {
      'totalCollection': totalCollection,
      'academyShare': academyShare,
      'remainingPool': remainingPool,
      'breakdown': breakdown,
      'totalStudents': totalStudents,
      'bioStudents': bioStudents,
      'csStudents': csStudents,
      'totalEnrollments': totalEnrollments,
    };
  }
}

// Custom painter result progress line chart
class StudentResultChart extends StatelessWidget {
  final List<Map<String, dynamic>> marks;
  const StudentResultChart({super.key, required this.marks});

  @override
  Widget build(BuildContext context) {
    if (marks.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('No marks history to plot comparison chart.', style: TextStyle(color: Colors.grey, fontSize: 13))),
      );
    }

    final double width = MediaQuery.of(context).size.width * 0.8;
    return Container(
      height: 140,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: CustomPaint(
        size: Size(width, 120),
        painter: LineChartPainter(marks: marks),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> marks;
  LineChartPainter({required this.marks});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 1.0;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Draw horizontal grid lines for 0%, 50%, 100%
    for (double yPct in [0.0, 0.5, 1.0]) {
      final y = size.height * (1.0 - yPct);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      
      textPainter.text = TextSpan(
        text: '${(yPct * 100).toInt()}%',
        style: const TextStyle(color: Colors.grey, fontSize: 9),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(-25, y - 6));
    }

    if (marks.isEmpty) return;

    final points = <Offset>[];
    final double xStep = marks.length > 1 ? size.width / (marks.length - 1) : size.width;

    for (int i = 0; i < marks.length; i++) {
      final m = marks[i];
      final obt = (m['marks_obtained'] as num).toDouble();
      final tot = (m['total_marks'] as num).toDouble();
      final double pct = tot > 0 ? (obt / tot) : 0.0;
      
      final x = i * xStep;
      final y = size.height * (1.0 - pct);
      points.add(Offset(x, y));
      
      canvas.drawCircle(Offset(x, y), 5.0, dotPaint);

      textPainter.text = TextSpan(
        text: 'T${i + 1}',
        style: const TextStyle(fontSize: 8, color: Colors.grey),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - 5, size.height + 4));
    }

    if (points.length > 1) {
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ---------------- FORGOT PASSWORD SCREEN ----------------
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userOrMobileCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  void _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_newPasswordCtrl.text != _confirmPasswordCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match.'), backgroundColor: Colors.red),
      );
      return;
    }

    final db = LocalDataService.instance;
    final term = _userOrMobileCtrl.text.trim();
    
    // Check admins
    final admins = await db.queryAll('admins');
    final activeAdmin = admins.firstWhere(
      (a) => (a['username'] == term || a['mobile_number'] == term),
      orElse: () => {},
    );

    if (activeAdmin.isNotEmpty) {
      await db.update('admins', {'password': _newPasswordCtrl.text}, where: 'id = ?', whereArgs: [activeAdmin['id']]);
      _showSuccess();
      return;
    }

    // Check teachers
    final teachers = await db.queryAll('teachers');
    final activeTeacher = teachers.firstWhere(
      (t) => (t['mobile_number'] == term || t['name'] == term),
      orElse: () => {},
    );

    if (activeTeacher.isNotEmpty) {
      await db.update('teachers', {'password': _newPasswordCtrl.text}, where: 'id = ?', whereArgs: [activeTeacher['id']]);
      _showSuccess();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No record found matching this username or mobile number.'), backgroundColor: Colors.red),
    );
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password reset successfully! Please log in.'), backgroundColor: Colors.green),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Password Reset')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: AppStyles.flatCardDecoration(context),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_reset, size: 48, color: AppColors.primary),
                  const SizedBox(height: 12),
                  const Text('Reset Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text(
                    'Fully offline verification. Enter your registered username or mobile number to set a new password.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _userOrMobileCtrl,
                    decoration: const InputDecoration(labelText: 'Username or Registered Mobile', prefixIcon: Icon(Icons.phone)),
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _newPasswordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock)),
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _confirmPasswordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Confirm New Password', prefixIcon: Icon(Icons.lock_clock)),
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _resetPassword,
                      style: AppStyles.flatButtonStyle(backgroundColor: AppColors.primary),
                      child: const Text('RESET PASSWORD', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- PARENT PORTAL (NO LOGIN REQUIRED) ----------------
class ParentPortalNoLoginScreen extends StatefulWidget {
  const ParentPortalNoLoginScreen({super.key});

  @override
  State<ParentPortalNoLoginScreen> createState() => _ParentPortalNoLoginScreenState();
}

class _ParentPortalNoLoginScreenState extends State<ParentPortalNoLoginScreen> {
  final _mobileCtrl = TextEditingController();
  List<Map<String, dynamic>> _matchedStudents = [];
  bool _hasSearched = false;
  bool _isLoading = false;

  void _searchStudents() async {
    final mob = _mobileCtrl.text.trim();
    if (mob.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a registered parent mobile number.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    final db = LocalDataService.instance;
    final all = await db.queryAll('students');
    
    setState(() {
      _matchedStudents = all.where((s) => s['parent_mobile'] == mob).toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parent Portal')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Access Student Reports',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 6),
            const Text(
              'Enter your registered parent mobile number to lookup academic profiles, results, and fee statuses. Fully offline portal, no session stored.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _mobileCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Parent Registered Mobile Number',
                      prefixIcon: Icon(Icons.phone, color: AppColors.secondary),
                      hintText: 'e.g. 03007654321',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.search),
                  label: const Text('LOOKUP'),
                  onPressed: _searchStudents,
                )
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_hasSearched) ...[
              Text(
                'Lookup Results (${_matchedStudents.length} students found)',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _matchedStudents.isEmpty
                    ? const Center(child: Text('No students found for this mobile number.', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: _matchedStudents.length,
                        itemBuilder: (context, index) {
                          final s = _matchedStudents[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.secondary,
                                child: Icon(Icons.person, color: Colors.white),
                              ),
                              title: Text(s['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('Roll: ${s['roll_number']} — Class ${s['class']}th ${s['section']}'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  SlideRightRoute(page: ParentStudentDetailScreen(student: s)),
                                );
                              },
                            ),
                          );
                        },
                      ),
              )
            ] else
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.family_restroom, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('Enter registered parent mobile above to search reports.', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ParentStudentDetailScreen extends StatefulWidget {
  final Map<String, dynamic> student;
  const ParentStudentDetailScreen({super.key, required this.student});

  @override
  State<ParentStudentDetailScreen> createState() => _ParentStudentDetailScreenState();
}

class _ParentStudentDetailScreenState extends State<ParentStudentDetailScreen> {
  List<Map<String, dynamic>> _fees = [];
  List<Map<String, dynamic>> _exams = [];
  List<Map<String, dynamic>> _marks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    final db = LocalDataService.instance;
    final allFees = await db.queryAll('fees');
    _fees = allFees.where((f) => f['student_id'] == widget.student['id']).toList();

    _exams = await db.queryAll('exams');
    
    final allMarks = await db.queryAll('marks');
    _marks = allMarks.where((m) => m['student_id'] == widget.student['id']).toList();

    setState(() {
      _isLoading = false;
    });
  }

  Future<String> _getPositionForExam(String examId) async {
    final db = LocalDataService.instance;
    final allMarks = await db.queryAll('marks');
    final examMarks = allMarks.where((m) => m['exam_id'] == examId).toList();
    
    final Map<String, List<Map<String, dynamic>>> studentMarksMap = {};
    for (final m in examMarks) {
      final sId = m['student_id'] as String;
      studentMarksMap.putIfAbsent(sId, () => []).add(m);
    }
    
    final List<Map<String, dynamic>> rankings = [];
    studentMarksMap.forEach((sId, list) {
      double obt = 0.0;
      double tot = 0.0;
      for (final m in list) {
        obt += (m['marks_obtained'] as num).toDouble();
        tot += (m['total_marks'] as num).toDouble();
      }
      double pct = tot > 0 ? (obt / tot * 100) : 0.0;
      rankings.add({
        'student_id': sId,
        'percentage': pct,
      });
    });
    
    rankings.sort((a, b) => (b['percentage'] as double).compareTo(a['percentage'] as double));
    int index = rankings.indexWhere((r) => r['student_id'] == widget.student['id']);
    int pos = index != -1 ? index + 1 : 1;
    if (pos == 1) return '1st';
    if (pos == 2) return '2nd';
    if (pos == 3) return '3rd';
    return '${pos}th';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.student['name'] as String),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.person), text: 'Profile'),
              Tab(icon: Icon(Icons.payments), text: 'Fee Status'),
              Tab(icon: Icon(Icons.assignment), text: 'Exam Results'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildProfileTab(),
            _buildFeeTab(),
            _buildResultsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Student Identification', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              _buildRow('Full Name', widget.student['name']),
              _buildRow('Father\'s Name', widget.student['father_name']),
              _buildRow('Class Roll Number', widget.student['roll_number'].toString()),
              _buildRow('Enrolled Class', '${widget.student['class']}th Class'),
              _buildRow('Section', widget.student['section']),
              _buildRow('Optional Subject Group', widget.student['optional_group']),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeeTab() {
    return _fees.isEmpty
        ? const Center(child: Text('No fee records present.', style: TextStyle(color: Colors.grey)))
        : ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _fees.length,
            itemBuilder: (context, index) {
              final f = _fees[index];
              final status = f['status'] as String;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  title: Text('${f['month']} ${f['year']} Fee Period', style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: buildFeeStatusBadge(status),
                ),
              );
            },
          );
  }

  String _calculateGrade(double pct) {
    if (pct >= 90) return 'A+';
    if (pct >= 80) return 'A';
    if (pct >= 70) return 'B';
    if (pct >= 60) return 'C';
    if (pct >= 50) return 'D';
    return 'F';
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A+':
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.blue;
      case 'C':
        return Colors.orange;
      case 'D':
        return Colors.amber;
      default:
        return Colors.red;
    }
  }

  Widget _buildResultsTab() {
    if (_marks.isEmpty) {
      return const Center(child: Text('No exam results recorded.', style: TextStyle(color: Colors.grey)));
    }

    // Group marks by exam_id
    final Map<String, List<Map<String, dynamic>>> examMarksMap = {};
    for (final m in _marks) {
      final examId = m['exam_id'] as String;
      examMarksMap.putIfAbsent(examId, () => []).add(m);
    }

    final examIds = examMarksMap.keys.toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: examIds.length,
      itemBuilder: (context, index) {
        final examId = examIds[index];
        final marksList = examMarksMap[examId]!;
        final exam = _exams.firstWhere((e) => e['id'] == examId, orElse: () => {});
        final examName = exam.isNotEmpty ? exam['exam_name'] as String : 'General Exam';
        
        double totalObtained = 0.0;
        double totalMax = 0.0;
        for (final m in marksList) {
          totalObtained += (m['marks_obtained'] as num).toDouble();
          totalMax += (m['total_marks'] as num).toDouble();
        }
        double percentage = totalMax > 0 ? (totalObtained / totalMax * 100) : 0.0;
        final overallGrade = _calculateGrade(percentage);

        return FutureBuilder<String>(
          future: _getPositionForExam(examId),
          builder: (context, snapshot) {
            final position = snapshot.data ?? '1st';
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 12),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark ? AppColors.darkBorder : Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    // Faded logo watermark
                    Positioned.fill(
                      child: Opacity(
                        opacity: isDark ? 0.03 : 0.05,
                        child: Container(
                          margin: const EdgeInsets.all(30),
                          child: Image.asset(
                            'assets/images/logo.jpg',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    // Report card content
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'THE EXCELLENT SCIENCE ACADEMY',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.accent : AppColors.primary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    examName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              // Overall Grade Badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: _getGradeColor(overallGrade).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _getGradeColor(overallGrade).withValues(alpha: 0.4),
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      'GRADE',
                                      style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey),
                                    ),
                                    Text(
                                      overallGrade,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: _getGradeColor(overallGrade),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, thickness: 1.5),
                          const SizedBox(height: 12),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Roll No: ${widget.student['roll_number']}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                'Class Rank: $position',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Table of Marks with alternating rows
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: isDark ? AppColors.darkBorder : Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Table(
                              columnWidths: const {
                                0: FlexColumnWidth(2),
                                1: FlexColumnWidth(1.2),
                                2: FlexColumnWidth(1),
                              },
                              children: [
                                // Table Header
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                                  ),
                                  children: const [
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                      child: Text('SUBJECT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                      child: Text('MARKS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.right),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                      child: Text('GRADE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center),
                                    ),
                                  ],
                                ),
                                // Table Body with alternating row colors
                                ...List.generate(marksList.length, (i) {
                                  final m = marksList[i];
                                  final double obt = (m['marks_obtained'] as num).toDouble();
                                  final double tot = (m['total_marks'] as num).toDouble();
                                  final double pct = tot > 0 ? (obt / tot * 100) : 0.0;
                                  final subjectGrade = _calculateGrade(pct);
                                  final isEvenRow = i % 2 == 0;
                                  final rowColor = isEvenRow
                                      ? (isDark ? Colors.grey.shade900.withValues(alpha: 0.3) : Colors.grey.shade50)
                                      : Colors.transparent;

                                  return TableRow(
                                    decoration: BoxDecoration(color: rowColor),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                        child: Text(
                                          m['subject'] as String,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                        child: Text(
                                          '${m['marks_obtained']} / ${m['total_marks']}',
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                                        child: Center(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: _getGradeColor(subjectGrade).withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              subjectGrade,
                                              style: TextStyle(
                                                color: _getGradeColor(subjectGrade),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total: ${totalObtained.toStringAsFixed(0)} / ${totalMax.toStringAsFixed(0)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                'Percentage: ${percentage.toStringAsFixed(1)}%',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ---------------- SUBJECT AUTHORIZATION SCREEN ----------------
class AdminSubjectAuthScreen extends StatefulWidget {
  const AdminSubjectAuthScreen({super.key});

  @override
  State<AdminSubjectAuthScreen> createState() => _AdminSubjectAuthScreenState();
}

class _AdminSubjectAuthScreenState extends State<AdminSubjectAuthScreen> {
  List<Map<String, dynamic>> _teachers = [];
  List<Map<String, dynamic>> _authorizations = [];
  bool _isLoading = true;
  String _selectedSubject = 'Chemistry';

  @override
  void initState() {
    super.initState();
    _loadAuthData();
  }

  Future<void> _loadAuthData() async {
    final db = LocalDataService.instance;
    final allTeachers = await db.queryAll('teachers');
    final allAuths = await db.queryAll('teacher_subject_authorization');
    setState(() {
      _teachers = allTeachers;
      _authorizations = allAuths.where((a) => a['revoked_at'] == null).toList();
      _isLoading = false;
    });
  }

  void _grantAuthorization(String teacherId) async {
    final db = LocalDataService.instance;
    
    // Check if already authorized
    final exists = _authorizations.any((a) => a['teacher_id'] == teacherId && a['subject'] == _selectedSubject);
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teacher is already authorized for this subject.')),
      );
      return;
    }

    final Map<String, dynamic> newAuth = {
      'teacher_id': teacherId,
      'subject': _selectedSubject,
      'granted_by': 'admin',
      'granted_at': DateTime.now().toIso8601String(),
    };
    await db.insert('teacher_subject_authorization', newAuth);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Subject authorization granted successfully!'), backgroundColor: Colors.green),
    );
    _loadAuthData();
  }

  void _revokeAuthorization(String authId) async {
    final db = LocalDataService.instance;
    await db.update(
      'teacher_subject_authorization',
      {'revoked_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [authId],
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Subject authorization revoked successfully!'), backgroundColor: Colors.orange),
    );
    _loadAuthData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Subject Authorization')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _teachers.length,
        itemBuilder: (context, index) {
          final t = _teachers[index];
          final tId = t['id'] as String;
          final extraAuths = _authorizations.where((a) => a['teacher_id'] == tId).toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      buildProfileAvatar(t['profile_picture'] as String?, name: t['name'] as String, radius: 20),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Primary Subject: ${t['assigned_subject']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Extra Authorized Subjects:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  extraAuths.isEmpty
                      ? const Text('None', style: TextStyle(color: Colors.grey, fontSize: 12))
                      : Wrap(
                          spacing: 8,
                          children: extraAuths.map((auth) {
                            return Chip(
                              label: Text(auth['subject'] as String, style: const TextStyle(fontSize: 11)),
                              onDeleted: () => _revokeAuthorization(auth['id'] as String),
                            );
                          }).toList(),
                        ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Text('Authorize extra: ', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _selectedSubject,
                        items: const [
                          DropdownMenuItem(value: 'Mathematics', child: Text('Mathematics')),
                          DropdownMenuItem(value: 'Chemistry', child: Text('Chemistry')),
                          DropdownMenuItem(value: 'English', child: Text('English')),
                          DropdownMenuItem(value: 'Physics', child: Text('Physics')),
                          DropdownMenuItem(value: 'Biology', child: Text('Biology')),
                          DropdownMenuItem(value: 'Computer Science', child: Text('Computer Science')),
                        ],
                        onChanged: (val) => setState(() => _selectedSubject = val!),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () => _grantAuthorization(tId),
                        child: const Text('Grant Extra'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------- ACADEMY REPORTS PANEL SCREEN ----------------
class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _selectedMonth = 'July';
  int _selectedYear = 2026;
  int _selectedClass = 9;
  String _selectedSection = 'Boys';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Academy Reports Panel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            _buildReportCard(
              title: 'Student Directory Directory',
              icon: Icons.school,
              desc: 'Export a PDF of all enrolled students sorted by class.',
              btnLabel: 'GENERATE STUDENT PDF',
              onPressed: () async {
                final db = LocalDataService.instance;
                final all = await db.queryAll('students');
                final rows = all.map((s) => [
                  s['roll_number'].toString(),
                  s['name'] as String,
                  '${s['class']}th',
                  s['section'] as String,
                  s['optional_group'] as String,
                  s['fee_category'] as String,
                ]).toList();
                await PDFService.instance.generateTableReport(
                  reportTitle: 'Academy Students Directory',
                  headers: ['Roll #', 'Student Name', 'Class', 'Section', 'Group', 'Fee Category'],
                  rows: rows,
                );
              },
            ),
            const SizedBox(height: 16),
            _buildReportCard(
              title: 'Attendance Sheet Report',
              icon: Icons.assignment_turned_in,
              desc: 'Configure Class and Section to download attendance statistics.',
              btnLabel: 'GENERATE ATTENDANCE PDF',
              config: Row(
                children: [
                  const Text('Class: '),
                  DropdownButton<int>(
                    value: _selectedClass,
                    items: const [
                      DropdownMenuItem(value: 9, child: Text('9th')),
                      DropdownMenuItem(value: 10, child: Text('10th')),
                    ],
                    onChanged: (val) => setState(() => _selectedClass = val!),
                  ),
                  const SizedBox(width: 20),
                  const Text('Section: '),
                  DropdownButton<String>(
                    value: _selectedSection,
                    items: const [
                      DropdownMenuItem(value: 'Boys', child: Text('Boys')),
                      DropdownMenuItem(value: 'Girls', child: Text('Girls')),
                    ],
                    onChanged: (val) => setState(() => _selectedSection = val!),
                  ),
                ],
              ),
              onPressed: () async {
                final db = LocalDataService.instance;
                final allAtt = await db.queryAll('attendance');
                final students = await db.queryAll('students');
                final classStudentIds = students
                    .where((s) => s['class'] == _selectedClass && s['section'] == _selectedSection)
                    .map((s) => s['id'] as String)
                    .toSet();

                final filtered = allAtt.where((a) => classStudentIds.contains(a['student_id'])).toList();
                
                final rows = filtered.map((a) {
                  final s = students.firstWhere((st) => st['id'] == a['student_id'], orElse: () => {});
                  return [
                    s.isNotEmpty ? s['roll_number'].toString() : 'N/A',
                    s.isNotEmpty ? s['name'] as String : 'N/A',
                    a['date'] as String,
                    a['status'] as String,
                  ];
                }).toList();

                await PDFService.instance.generateTableReport(
                  reportTitle: 'Attendance Report (Class $_selectedClass $_selectedSection)',
                  headers: ['Roll #', 'Student Name', 'Date', 'Status'],
                  rows: rows,
                );
              },
            ),
            const SizedBox(height: 16),
            _buildReportCard(
              title: 'Fee Period Defaulter Sheet',
              icon: Icons.money_off,
              desc: 'Select fee period month & year to fetch unpaid/unsettled fees.',
              btnLabel: 'GENERATE DEFAULTER PDF',
              config: _buildPeriodConfig(),
              onPressed: () async {
                final db = LocalDataService.instance;
                final allFees = await db.queryAll('fees');
                final students = await db.queryAll('students');
                
                final unpaid = allFees.where((f) => 
                  f['month'] == _selectedMonth && 
                  f['year'] == _selectedYear && 
                  f['status'] == 'Unpaid'
                ).toList();

                final rows = unpaid.map((f) {
                  final s = students.firstWhere((st) => st['id'] == f['student_id'], orElse: () => {});
                  return [
                    s.isNotEmpty ? s['roll_number'].toString() : 'N/A',
                    s.isNotEmpty ? s['name'] as String : 'N/A',
                    f['month'] as String,
                    'Rs. ${f['amount_due']}',
                    f['status'] as String,
                  ];
                }).toList();

                await PDFService.instance.generateTableReport(
                  reportTitle: 'Fee Defaulters List - $_selectedMonth $_selectedYear',
                  headers: ['Roll #', 'Student Name', 'Month', 'Amount Due', 'Status'],
                  rows: rows,
                );
              },
            ),
            const SizedBox(height: 16),
            _buildReportCard(
              title: 'Teacher Salaries Audit Sheet',
              icon: Icons.receipt_long,
              desc: 'Generate salaries breakdown based on configuration parameters.',
              btnLabel: 'GENERATE SALARY PDF',
              config: _buildPeriodConfig(),
              onPressed: () async {
                final calc = await SalaryCalculator.calculate(month: _selectedMonth, year: _selectedYear);
                final List<dynamic> breakdown = calc['breakdown'] ?? [];
                
                final rows = breakdown.map((s) => [
                  s['name'] as String,
                  s['subject'] as String,
                  'Rs. ${(s['salary'] as double).toStringAsFixed(0)}'
                ]).toList();

                await PDFService.instance.generateTableReport(
                  reportTitle: 'Teacher Salaries Breakdown - $_selectedMonth $_selectedYear',
                  headers: ['Teacher Name', 'Subject', 'Net Salary Share'],
                  rows: rows,
                );
              },
            ),
            const SizedBox(height: 16),
            _buildReportCard(
              title: 'General Expense Logs',
              icon: Icons.payments,
              desc: 'Export the complete chronological logs of expenses.',
              btnLabel: 'GENERATE EXPENSE PDF',
              onPressed: () async {
                final db = LocalDataService.instance;
                final expenses = await db.queryAll('expenses');
                final rows = expenses.map((e) => [
                  e['expense_date'] as String? ?? 'N/A',
                  e['description'] as String,
                  e['category'] as String,
                  'Rs. ${e['amount']}',
                ]).toList();

                await PDFService.instance.generateTableReport(
                  reportTitle: 'Academy Expenses Log',
                  headers: ['Date', 'Description', 'Category', 'Amount'],
                  rows: rows,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard({
    required String title,
    required IconData icon,
    required String desc,
    required String btnLabel,
    Widget? config,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.flatCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 8),
          Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          if (config != null) ...[
            const SizedBox(height: 12),
            config,
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.picture_as_pdf),
              label: Text(btnLabel),
              onPressed: onPressed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodConfig() {
    return Row(
      children: [
        const Text('Month: '),
        DropdownButton<String>(
          value: _selectedMonth,
          items: const [
            DropdownMenuItem(value: 'June', child: Text('June')),
            DropdownMenuItem(value: 'July', child: Text('July')),
          ],
          onChanged: (val) => setState(() => _selectedMonth = val!),
        ),
        const SizedBox(width: 20),
        const Text('Year: '),
        DropdownButton<int>(
          value: _selectedYear,
          items: const [
            DropdownMenuItem(value: 2026, child: Text('2026')),
          ],
          onChanged: (val) => setState(() => _selectedYear = val!),
        ),
      ],
    );
  }
}

// ---------------- SALARY CONFIG & BACKUP RESTORE SCREEN ----------------
class AdminSalarySettingsScreen extends StatefulWidget {
  const AdminSalarySettingsScreen({super.key});

  @override
  State<AdminSalarySettingsScreen> createState() => _AdminSalarySettingsScreenState();
}

class _AdminSalarySettingsScreenState extends State<AdminSalarySettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _academyShareCtrl = TextEditingController();
  final _teachingPoolCtrl = TextEditingController();
  
  // Teachers individual percentages controllers
  List<Map<String, dynamic>> _teachers = [];
  final Map<String, TextEditingController> _teacherControllers = {};

  bool _overrideSubjectRatios = false;
  final _bioShareCtrl = TextEditingController();
  final _csShareCtrl = TextEditingController();

  final _backupPathCtrl = TextEditingController(text: 'C:\\excellent_academy_backup.json');

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final db = LocalDataService.instance;
    final settings = db.getSalarySettings();

    _academyShareCtrl.text = (settings['academy_share_pct'] ?? 33.0).toString();
    _teachingPoolCtrl.text = (settings['teaching_pool_pct'] ?? 67.0).toString();

    _overrideSubjectRatios = settings['override_subject_ratios'] ?? false;
    _bioShareCtrl.text = (settings['bio_share_override'] ?? 0.0).toString();
    _csShareCtrl.text = (settings['cs_share_override'] ?? 0.0).toString();

    final allTeachers = await db.queryAll('teachers');
    _teachers = allTeachers;

    final Map<String, dynamic> teacherShares = settings['teacher_shares'] ?? {};
    for (final t in _teachers) {
      final tId = t['id'] as String;
      _teacherControllers[tId] = TextEditingController(
        text: teacherShares.containsKey(tId) ? teacherShares[tId].toString() : '',
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final double acad = double.tryParse(_academyShareCtrl.text) ?? 33.0;
    final double pool = double.tryParse(_teachingPoolCtrl.text) ?? 67.0;

    if ((acad + pool) != 100.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Academy share and teaching pool must sum up to 100%.'), backgroundColor: Colors.red),
      );
      return;
    }

    final Map<String, dynamic> teacherShares = {};
    _teacherControllers.forEach((key, controller) {
      if (controller.text.isNotEmpty) {
        teacherShares[key] = double.tryParse(controller.text) ?? 0.0;
      }
    });

    final db = LocalDataService.instance;
    await db.saveSalarySettings({
      'academy_share_pct': acad,
      'teaching_pool_pct': pool,
      'teacher_shares': teacherShares,
      'override_subject_ratios': _overrideSubjectRatios,
      'bio_share_override': double.tryParse(_bioShareCtrl.text) ?? 0.0,
      'cs_share_override': double.tryParse(_csShareCtrl.text) ?? 0.0,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Salary Configuration saved successfully!'), backgroundColor: Colors.green),
    );
  }

  void _triggerBackup() async {
    final path = _backupPathCtrl.text.trim();
    if (path.isEmpty) return;

    final success = await LocalDataService.instance.backupData(path);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup written successfully to $path!'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to write backup file. Check file paths and permissions.'), backgroundColor: Colors.red),
      );
    }
  }

  void _triggerRestore() async {
    final path = _backupPathCtrl.text.trim();
    if (path.isEmpty) return;

    final success = await LocalDataService.instance.restoreData(path);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data restored successfully from $path! Re-loading portal...'), backgroundColor: Colors.green),
      );
      _loadSettings();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to restore data. Verify that backup file exists at the path.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Salary & Backup Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Global Salary Pools Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _academyShareCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Academy Share %'),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _teachingPoolCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Teaching Pool %'),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  )
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              const Text('Optional Subject Ratios Overrides', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primary)),
              const SizedBox(height: 4),
              SwitchListTile(
                title: const Text('Manual Override Bio/CS default student ratio shares'),
                value: _overrideSubjectRatios,
                onChanged: (val) {
                  setState(() {
                    _overrideSubjectRatios = val;
                  });
                },
              ),
              if (_overrideSubjectRatios) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _bioShareCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Biology Manual Share % of pool'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _csShareCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Computer Sci Manual Share % of pool'),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              const Text('Individual Teacher Share Overrides (% of Pool)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primary)),
              const SizedBox(height: 12),
              ..._teachers.map((t) {
                final tId = t['id'] as String;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text('${t['name']} (${t['assigned_subject']})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _teacherControllers[tId],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Manual % (Optional)', hintText: 'e.g. 15.0'),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('SAVE SALARY SETTINGS'),
                  onPressed: _saveSettings,
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              const Text('System Backup & Restore', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primary)),
              const SizedBox(height: 8),
              const Text('Export all tables data to device file system in JSON format.', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _backupPathCtrl,
                decoration: const InputDecoration(labelText: 'Backup JSON File Path'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.download),
                      label: const Text('Backup DB'),
                      style: AppStyles.flatButtonStyle(backgroundColor: Colors.teal),
                      onPressed: _triggerBackup,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.upload),
                      label: const Text('Restore DB'),
                      style: AppStyles.flatButtonStyle(backgroundColor: Colors.orange),
                      onPressed: _triggerRestore,
                    ),
                  )
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
