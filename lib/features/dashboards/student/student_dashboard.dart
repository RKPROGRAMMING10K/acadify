import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/user_model.dart';
import '../../../widgets/dashboard_card.dart';
import '../../../widgets/profile_avatar.dart';
import '../../../widgets/notification_bell.dart';
import '../../attendance/attendance_screen.dart';
import '../../homework/homework_screen.dart';
import '../../exam/exam_screen.dart';
import '../../notices/notices_screen.dart';
import '../../timetable/timetable_screen.dart';
import '../../profile/student_profile_screen.dart';

class StudentDashboard extends ConsumerStatefulWidget {
  const StudentDashboard({super.key});

  @override
  ConsumerState<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends ConsumerState<StudentDashboard>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  int _selectedBottomIndex = 0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // Reset bottom navigation to dashboard when app is resumed
      if (mounted) {
        setState(() {
          _selectedBottomIndex = 0;
        });
      }
    }
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
        );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.bounceOut),
    );

    // Start animations with delay
    Future.delayed(const Duration(milliseconds: 200), () {
      _fadeController.forward();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      _slideController.forward();
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      _scaleController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      extendBody: true,
      backgroundColor: theme.colorScheme.surface,
      appBar: _buildAppBar(context, user, theme),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([
              _fadeController,
              _slideController,
              _scaleController,
            ]),
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: _buildBody(context, user, theme),
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavigationBar(theme),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    User? user,
    ThemeData theme,
  ) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.studentColor,
              AppColors.studentColor.withOpacity(0.8),
              AppColors.info.withOpacity(0.6),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.studentColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.school, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Student Portal',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Welcome back!',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          child: const NotificationBell(),
        ),
        Container(
          margin: const EdgeInsets.only(right: 16, left: 8),
          child: PopupMenuButton<String>(
            offset: const Offset(-10, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: ProfileAvatar(
                name: user?.name ?? 'Student',
                size: 32,
                backgroundColor: Colors.white,
              ),
            ),
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                height: 60,
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context); // Close the popup menu
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const StudentProfileScreen(),
                      ),
                    ).then((_) {
                      // Reset bottom navigation to dashboard when returning
                      setState(() {
                        _selectedBottomIndex = 0;
                      });
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        ProfileAvatar(
                          name: user?.name ?? 'Student',
                          size: 40,
                          backgroundColor: AppColors.studentColor.withOpacity(
                            0.1,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                user?.name ?? 'Student',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Student Account • Tap to view profile',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ),
                onTap: null,
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'profile',
                child: _buildMenuTile(
                  Icons.person_outline,
                  'View Profile',
                  AppColors.studentColor,
                ),
              ),
              PopupMenuItem<String>(
                value: 'settings',
                child: _buildMenuTile(
                  Icons.settings_outlined,
                  'Settings',
                  AppColors.studentColor,
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'logout',
                child: _buildMenuTile(
                  Icons.logout_outlined,
                  'Logout',
                  Colors.red.shade600,
                ),
              ),
            ],
            onSelected: (value) async {
              if (value == 'logout') {
                await ref.read(authProvider.notifier).logout();
              } else if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StudentProfileScreen(),
                  ),
                ).then((_) {
                  // Reset bottom navigation to dashboard when returning
                  setState(() {
                    _selectedBottomIndex = 0;
                  });
                });
              } else {
                _showFeatureComingSoon(context, value.toUpperCase());
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMenuTile(IconData icon, String title, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, User? user, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card with Gradient
          _buildWelcomeCard(context, user, theme),

          const SizedBox(height: 24),

          // Quick Stats Row
          _buildQuickStats(context, theme),

          const SizedBox(height: 32),

          // Today's Timetable Section
          _buildTimetableSection(context, theme),

          const SizedBox(height: 32),

          // Features Section Title
          Text(
            'Academic Features',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),

          const SizedBox(height: 16),

          // Animated Features Grid
          _buildFeaturesGrid(context),

          const SizedBox(height: 100), // Space for bottom nav
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, User? user, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.studentColor.withOpacity(0.1),
            AppColors.info.withOpacity(0.05),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.studentColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.name ?? 'Student',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.studentColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ready for another day of learning? 🎓',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.studentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.waving_hand,
                  size: 32,
                  color: AppColors.studentColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _buildAnimatedStatCard(
            context,
            'Attendance',
            '92%',
            Icons.check_circle_outline,
            AppColors.success,
            0,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildAnimatedStatCard(
            context,
            'Average',
            '87%',
            Icons.trending_up,
            AppColors.info,
            200,
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    int delay,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.elasticOut,
      builder: (context, animation, child) {
        return Transform.scale(
          scale: animation,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.2), width: 1),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeaturesGrid(BuildContext context) {
    final features = [
      {
        'title': 'Attendance',
        'subtitle': 'View attendance record',
        'icon': Icons.event_available,
        'color': AppColors.success,
      },
      {
        'title': 'Homework',
        'subtitle': 'Check assignments',
        'icon': Icons.assignment,
        'color': AppColors.warning,
      },
      {
        'title': 'Exams',
        'subtitle': 'Exam schedule & results',
        'icon': Icons.quiz,
        'color': AppColors.info,
      },
      {
        'title': 'Results',
        'subtitle': 'Academic performance',
        'icon': Icons.grade,
        'color': AppColors.primary,
      },
      {
        'title': 'Notices',
        'subtitle': 'Important announcements',
        'icon': Icons.campaign,
        'color': AppColors.error,
      },
      {
        'title': 'Timetable',
        'subtitle': 'Class schedule',
        'icon': Icons.schedule,
        'color': AppColors.secondary,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85, // Changed from 1.1 to provide more height
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 600 + (index * 100)),
          curve: Curves.elasticOut,
          builder: (context, animation, child) {
            return Transform.scale(
              scale: animation,
              child: DashboardCard(
                title: feature['title'] as String,
                subtitle: feature['subtitle'] as String,
                icon: feature['icon'] as IconData,
                color: feature['color'] as Color,
                onTap: () =>
                    _handleFeatureTap(context, feature['title'] as String),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBottomNavigationBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey.shade50, Colors.white],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.studentColor.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: AppColors.studentColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildUniqueNavItem(
            Icons.dashboard_outlined,
            Icons.dashboard,
            'Dashboard',
            0,
          ),
          _buildUniqueNavItem(
            Icons.schedule_outlined,
            Icons.schedule,
            'Timetable',
            1,
          ),
          _buildUniqueNavItem(
            Icons.assignment_outlined,
            Icons.assignment,
            'Homework',
            2,
          ),
          _buildUniqueNavItem(Icons.person_outline, Icons.person, 'Profile', 3),
        ],
      ),
    );
  }

  Widget _buildUniqueNavItem(
    IconData unselectedIcon,
    IconData selectedIcon,
    String label,
    int index,
  ) {
    final isSelected = _selectedBottomIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedBottomIndex = index;
        });
        _handleBottomNavTap(index);
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: isSelected ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.elasticOut,
        builder: (context, animation, child) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.studentColor.withOpacity(0.1),
                        AppColors.studentColor.withOpacity(0.05),
                      ],
                    )
                  : null,
              borderRadius: BorderRadius.circular(20),
              border: isSelected
                  ? Border.all(
                      color: AppColors.studentColor.withOpacity(0.2),
                      width: 1.5,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background glow for selected item
                    if (isSelected)
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.studentColor.withOpacity(0.2),
                              AppColors.studentColor.withOpacity(0.05),
                            ],
                          ),
                        ),
                      ),
                    // Icon with animation
                    AnimatedScale(
                      scale: isSelected ? 1.2 : 1.0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.elasticOut,
                      child: Icon(
                        isSelected ? selectedIcon : unselectedIcon,
                        color: isSelected
                            ? AppColors.studentColor
                            : Colors.grey.shade500,
                        size: 24,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Label with slide animation
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  height: isSelected ? 18 : 14,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: TextStyle(
                      fontSize: isSelected ? 12 : 10,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.studentColor
                          : Colors.grey.shade500,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleBottomNavTap(int index) {
    // Only update the selected index if staying on dashboard
    if (index == 0) {
      // Dashboard - already here, no navigation needed
      return;
    }

    // For other tabs, navigate but don't update the selected index immediately
    // The index will be reset when returning to dashboard
    switch (index) {
      case 1:
        // Navigate to Timetable
        Navigator.of(context)
            .push(
              MaterialPageRoute(builder: (context) => const TimetableScreen()),
            )
            .then((_) {
              // Reset to dashboard tab when returning
              setState(() {
                _selectedBottomIndex = 0;
              });
            });
        break;
      case 2:
        // Navigate to Homework
        Navigator.of(context)
            .push(
              MaterialPageRoute(builder: (context) => const HomeworkScreen()),
            )
            .then((_) {
              // Reset to dashboard tab when returning
              setState(() {
                _selectedBottomIndex = 0;
              });
            });
        break;
      case 3:
        // Navigate to Profile
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (context) => const StudentProfileScreen(),
              ),
            )
            .then((_) {
              // Reset to dashboard tab when returning
              setState(() {
                _selectedBottomIndex = 0;
              });
            });
        break;
    }
  }

  // Timetable Section
  Widget _buildTimetableSection(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Today\'s Schedule',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.studentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _getTodayDate(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.studentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTimetableCard(context, theme),
      ],
    );
  }

  Widget _buildTimetableCard(BuildContext context, ThemeData theme) {
    final todayLectures = _getTodayLectures();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            AppColors.info.withOpacity(0.02),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.studentColor.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: AppColors.studentColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.studentColor.withOpacity(0.1),
                  AppColors.studentColor.withOpacity(0.05),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.studentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.schedule,
                    color: AppColors.studentColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Class Schedule',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.studentColor,
                        ),
                      ),
                      Text(
                        '${todayLectures.length} lectures today',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildCurrentTimeIndicator(theme),
              ],
            ),
          ),
          if (todayLectures.isEmpty)
            Container(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  Icon(
                    Icons.free_breakfast,
                    size: 48,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No classes today!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Enjoy your free day 🎉',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: todayLectures.length,
              itemBuilder: (context, index) {
                return _buildLectureItem(
                  context,
                  todayLectures[index],
                  theme,
                  index,
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildLectureItem(
    BuildContext context,
    Map<String, dynamic> lecture,
    ThemeData theme,
    int index,
  ) {
    final isCurrentLecture = _isCurrentLecture(lecture);
    final isUpcoming = _isUpcomingLecture(lecture);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOutBack,
      builder: (context, animation, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - animation)),
          child: Opacity(
            opacity: animation.clamp(0.0, 1.0), // Clamp opacity to valid range
            child: Container(
              margin: EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: index == 2 ? 20 : 12, // More space for last item
              ),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCurrentLecture
                    ? AppColors.success.withOpacity(0.1)
                    : isUpcoming
                    ? AppColors.info.withOpacity(0.05)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCurrentLecture
                      ? AppColors.success.withOpacity(0.3)
                      : isUpcoming
                      ? AppColors.info.withOpacity(0.2)
                      : Colors.grey.shade200,
                  width: isCurrentLecture ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  // Time indicator
                  Container(
                    width: 4,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isCurrentLecture
                          ? AppColors.success
                          : isUpcoming
                          ? AppColors.info
                          : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Lecture details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lecture['subject'] as String,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isCurrentLecture
                                      ? AppColors.success
                                      : theme.colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isCurrentLecture)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.success,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'LIVE',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${lecture['time']} • Room ${lecture['room']}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lecture['professor'] as String,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Action icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          (isCurrentLecture
                                  ? AppColors.success
                                  : isUpcoming
                                  ? AppColors.info
                                  : Colors.grey.shade400)
                              .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isCurrentLecture
                          ? Icons.play_circle_outline
                          : isUpcoming
                          ? Icons.notifications_active_outlined
                          : Icons.check_circle_outline,
                      color: isCurrentLecture
                          ? AppColors.success
                          : isUpcoming
                          ? AppColors.info
                          : Colors.grey.shade400,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurrentTimeIndicator(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.success.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            _getCurrentTime(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for timetable functionality
  String _getTodayDate() {
    final now = DateTime.now();
    const days = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${days[now.weekday % 7]}, ${months[now.month - 1]} ${now.day}';
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour > 12
        ? now.hour - 12
        : (now.hour == 0 ? 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  List<Map<String, dynamic>> _getTodayLectures() {
    final now = DateTime.now();
    final dayOfWeek = now.weekday;

    // Sample timetable data - in a real app, this would come from an API
    final timetable = {
      1: [
        // Monday
        {
          'subject': 'Mathematics',
          'time': '9:00 - 10:00 AM',
          'room': '101',
          'professor': 'Dr. Smith',
          'startHour': 9,
          'endHour': 10,
        },
        {
          'subject': 'Physics',
          'time': '11:00 - 12:00 PM',
          'room': '203',
          'professor': 'Prof. Johnson',
          'startHour': 11,
          'endHour': 12,
        },
        {
          'subject': 'Chemistry',
          'time': '2:00 - 3:00 PM',
          'room': '305',
          'professor': 'Dr. Wilson',
          'startHour': 14,
          'endHour': 15,
        },
      ],
      2: [
        // Tuesday
        {
          'subject': 'English Literature',
          'time': '10:00 - 11:00 AM',
          'room': '102',
          'professor': 'Ms. Davis',
          'startHour': 10,
          'endHour': 11,
        },
        {
          'subject': 'History',
          'time': '1:00 - 2:00 PM',
          'room': '201',
          'professor': 'Prof. Brown',
          'startHour': 13,
          'endHour': 14,
        },
      ],
      3: [
        // Wednesday
        {
          'subject': 'Computer Science',
          'time': '9:00 - 10:00 AM',
          'room': '301',
          'professor': 'Dr. Anderson',
          'startHour': 9,
          'endHour': 10,
        },
        {
          'subject': 'Biology',
          'time': '11:00 - 12:00 PM',
          'room': '204',
          'professor': 'Prof. Taylor',
          'startHour': 11,
          'endHour': 12,
        },
      ],
      4: [
        // Thursday
        {
          'subject': 'Art & Design',
          'time': '10:00 - 11:00 AM',
          'room': '401',
          'professor': 'Ms. Garcia',
          'startHour': 10,
          'endHour': 11,
        },
      ],
      5: [
        // Friday
        {
          'subject': 'Physical Education',
          'time': '9:00 - 10:00 AM',
          'room': 'Gym',
          'professor': 'Coach Miller',
          'startHour': 9,
          'endHour': 10,
        },
        {
          'subject': 'Music',
          'time': '2:00 - 3:00 PM',
          'room': 'Music Room',
          'professor': 'Mr. Lee',
          'startHour': 14,
          'endHour': 15,
        },
      ],
    };

    return timetable[dayOfWeek] ?? [];
  }

  bool _isCurrentLecture(Map<String, dynamic> lecture) {
    final now = DateTime.now();
    final startHour = lecture['startHour'] as int;
    final endHour = lecture['endHour'] as int;
    return now.hour >= startHour && now.hour < endHour;
  }

  bool _isUpcomingLecture(Map<String, dynamic> lecture) {
    final now = DateTime.now();
    final startHour = lecture['startHour'] as int;
    return now.hour < startHour;
  }

  void _handleFeatureTap(BuildContext context, String featureTitle) {
    switch (featureTitle) {
      case 'Attendance':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const AttendanceScreen()),
        );
        break;
      case 'Homework':
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const HomeworkScreen()));
        break;
      case 'Exams':
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const ExamScreen()));
        break;
      case 'Results':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const ExamScreen(initialTabIndex: 1),
          ),
        );
        break;
      case 'Notices':
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const NoticesScreen()));
        break;
      case 'Timetable':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const TimetableScreen()),
        );
        break;
      default:
        _showFeatureComingSoon(context, featureTitle);
        break;
    }
  }

  void _showFeatureComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.construction, color: AppColors.warning),
            const SizedBox(width: 12),
            const Text('Coming Soon'),
          ],
        ),
        content: Text(
          '$feature feature is under development and will be available soon!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.studentColor,
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
