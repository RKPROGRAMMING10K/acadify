import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/theme.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/profile_avatar.dart';

class StudentProfileScreen extends ConsumerStatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  ConsumerState<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  // Settings state variables
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _autoSyncEnabled = true;
  bool _offlineModeEnabled = false;

  // Form controllers
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _issueController = TextEditingController();
  final _nameController = TextEditingController();

  // Profile editing state
  File? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();
  String? _currentProfileImagePath;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _issueController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileState = ref.watch(profileProvider);
    final theme = Theme.of(context);

    // Update current profile image path from provider
    _currentProfileImagePath = profileState.profileImagePath;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, user, theme),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildProfileHeader(context, user, theme),
                _buildTabSection(context, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, User? user, ThemeData theme) {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                AppColors.primary.withOpacity(0.8),
                AppColors.studentColor,
              ],
            ),
          ),
          child: Container(
            padding: const EdgeInsets.only(top: 100, left: 24, right: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student Profile',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage your academic information',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => _showEditProfileDialog(context, user, theme),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    User? user,
    ThemeData theme,
  ) {
    return Container(
      transform: Matrix4.translationValues(0, -30, 0),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Profile Avatar Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: [
                // Profile Picture
                Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ProfileAvatar(
                        name: user?.name ?? 'Student',
                        size: 100,
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        textColor: AppColors.primary,
                        fontSize: 32,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.verified,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Student Name and ID
                Text(
                  user?.name ?? 'Student Name',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.studentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'ID: STU2024001',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.studentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Stats Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem(
                      context,
                      'Attendance',
                      '92.5%',
                      Icons.event_available,
                      AppColors.success,
                      theme,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.grey.shade300,
                    ),
                    _buildStatItem(
                      context,
                      'CGPA',
                      '8.7',
                      Icons.grade,
                      AppColors.info,
                      theme,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.grey.shade300,
                    ),
                    _buildStatItem(
                      context,
                      'Semester',
                      '6th',
                      Icons.school,
                      AppColors.warning,
                      theme,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildTabSection(BuildContext context, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Custom Tab Bar
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.studentColor],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey.shade600,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              tabs: const [
                Tab(text: 'Personal'),
                Tab(text: 'Academic'),
                Tab(text: 'Settings'),
              ],
            ),
          ),

          // Tab Content
          SizedBox(
            height: 600,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPersonalTab(context, theme),
                _buildAcademicTab(context, theme),
                _buildSettingsTab(context, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalTab(BuildContext context, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Personal Information', Icons.person, theme),
          const SizedBox(height: 16),

          _buildInfoCard([
            _buildInfoItem('Full Name', 'John Doe', Icons.badge),
            _buildInfoItem('Date of Birth', 'January 15, 2000', Icons.cake),
            _buildInfoItem('Gender', 'Male', Icons.person_outline),
            _buildInfoItem('Blood Group', 'O+', Icons.bloodtype),
          ], theme),

          const SizedBox(height: 24),
          _buildSectionTitle('Contact Information', Icons.contact_phone, theme),
          const SizedBox(height: 16),

          _buildInfoCard([
            _buildInfoItem('Email', 'john.doe@student.school.com', Icons.email),
            _buildInfoItem('Phone', '+1 (555) 123-4567', Icons.phone),
            _buildInfoItem(
              'Emergency Contact',
              '+1 (555) 987-6543',
              Icons.emergency,
            ),
            _buildInfoItem(
              'Address',
              '123 Student Street, Education City, EC 12345',
              Icons.location_on,
            ),
          ], theme),

          const SizedBox(height: 24),
          _buildSectionTitle(
            'Guardian Information',
            Icons.family_restroom,
            theme,
          ),
          const SizedBox(height: 16),

          _buildInfoCard([
            _buildInfoItem('Guardian Name', 'Robert Doe', Icons.person),
            _buildInfoItem('Relation', 'Father', Icons.family_restroom),
            _buildInfoItem('Guardian Phone', '+1 (555) 456-7890', Icons.phone),
            _buildInfoItem('Occupation', 'Software Engineer', Icons.work),
          ], theme),
        ],
      ),
    );
  }

  Widget _buildAcademicTab(BuildContext context, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Academic Details', Icons.school, theme),
          const SizedBox(height: 16),

          _buildInfoCard([
            _buildInfoItem('Student ID', 'STU2024001', Icons.badge),
            _buildInfoItem('Class', '12th Grade', Icons.class_),
            _buildInfoItem('Section', 'A', Icons.group),
            _buildInfoItem('Roll Number', '15', Icons.numbers),
            _buildInfoItem(
              'Admission Date',
              'August 15, 2022',
              Icons.calendar_today,
            ),
          ], theme),

          const SizedBox(height: 24),
          _buildSectionTitle('Current Performance', Icons.trending_up, theme),
          const SizedBox(height: 16),

          _buildPerformanceCard(theme),

          const SizedBox(height: 24),
          _buildSectionTitle('Subject Enrollment', Icons.menu_book, theme),
          const SizedBox(height: 16),

          _buildSubjectsCard(theme),
        ],
      ),
    );
  }

  Widget _buildSettingsTab(BuildContext context, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('App Settings', Icons.settings, theme),
          const SizedBox(height: 16),

          _buildSettingsCard([
            _buildSettingsItem(
              'Notifications',
              'Manage app notifications',
              Icons.notifications,
              _notificationsEnabled,
              (value) => _updateNotificationSettings(value),
              theme,
            ),
            _buildSettingsItem(
              'Dark Mode',
              'Toggle dark theme',
              Icons.dark_mode,
              _darkModeEnabled,
              (value) => _updateDarkMode(value),
              theme,
            ),
            _buildSettingsItem(
              'Auto Sync',
              'Sync data automatically',
              Icons.sync,
              _autoSyncEnabled,
              (value) => _updateAutoSync(value),
              theme,
            ),
            _buildSettingsItem(
              'Offline Mode',
              'Access content offline',
              Icons.offline_bolt,
              _offlineModeEnabled,
              (value) => _updateOfflineMode(value),
              theme,
            ),
          ], theme),

          const SizedBox(height: 24),
          _buildSectionTitle('Privacy & Security', Icons.security, theme),
          const SizedBox(height: 16),

          _buildActionCard([
            _buildActionItem(
              'Change Password',
              'Update your account password',
              Icons.lock,
              AppColors.warning,
              () => _showChangePasswordDialog(context, theme),
            ),
            _buildActionItem(
              'Privacy Settings',
              'Manage your privacy preferences',
              Icons.privacy_tip,
              AppColors.info,
              () => _showPrivacySettingsDialog(context, theme),
            ),
            _buildActionItem(
              'Two-Factor Authentication',
              'Enable 2FA for extra security',
              Icons.security,
              AppColors.success,
              () => _show2FADialog(context, theme),
            ),
          ], theme),

          const SizedBox(height: 24),
          _buildSectionTitle('Support', Icons.help, theme),
          const SizedBox(height: 16),

          _buildActionCard([
            _buildActionItem(
              'Help Center',
              'Get help and support',
              Icons.help_center,
              AppColors.primary,
              () => _showHelpCenterDialog(context, theme),
            ),
            _buildActionItem(
              'Report Issue',
              'Report bugs or problems',
              Icons.bug_report,
              AppColors.error,
              () => _showReportIssueDialog(context, theme),
            ),
            _buildActionItem(
              'About App',
              'App version and information',
              Icons.info,
              AppColors.secondary,
              () => _showAboutDialog(context, theme),
            ),
          ], theme),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(List<Widget> children, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.studentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.studentColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.success.withOpacity(0.1), Colors.white],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPerformanceItem('CGPA', '8.7', '10.0', AppColors.success),
              _buildPerformanceItem(
                'Attendance',
                '92.5%',
                '100%',
                AppColors.info,
              ),
              _buildPerformanceItem(
                'Assignments',
                '28/30',
                '30',
                AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.trending_up, color: AppColors.success),
                const SizedBox(width: 8),
                Text(
                  'Excellent Performance! Keep it up!',
                  style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceItem(
    String label,
    String value,
    String total,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          '/ $total',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildSubjectsCard(ThemeData theme) {
    final subjects = [
      {'name': 'Mathematics', 'code': 'MATH-301', 'credits': '4'},
      {'name': 'Physics', 'code': 'PHY-301', 'credits': '4'},
      {'name': 'Chemistry', 'code': 'CHEM-301', 'credits': '4'},
      {'name': 'English', 'code': 'ENG-301', 'credits': '3'},
      {'name': 'Computer Science', 'code': 'CS-301', 'credits': '4'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: subjects.map((subject) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.book, color: AppColors.info, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject['name']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        subject['code']!,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${subject['credits']} Credits',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsItem(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(List<Widget> children, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildActionItem(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
          ),
        ),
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
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey.shade400,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // Settings Update Methods
  void _updateNotificationSettings(bool value) {
    setState(() {
      _notificationsEnabled = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value ? 'Notifications enabled' : 'Notifications disabled',
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _updateDarkMode(bool value) {
    setState(() {
      _darkModeEnabled = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? 'Dark mode enabled' : 'Dark mode disabled'),
        backgroundColor: AppColors.info,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _updateAutoSync(bool value) {
    setState(() {
      _autoSyncEnabled = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? 'Auto sync enabled' : 'Auto sync disabled'),
        backgroundColor: AppColors.warning,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _updateOfflineMode(bool value) {
    setState(() {
      _offlineModeEnabled = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? 'Offline mode enabled' : 'Offline mode disabled'),
        backgroundColor: AppColors.secondary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Dialog Methods
  void _showEditProfileDialog(
    BuildContext context,
    User? user,
    ThemeData theme,
  ) {
    // Initialize controller with current user name
    _nameController.text = user?.name ?? 'Student Name';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.edit, color: AppColors.primary),
              const SizedBox(width: 12),
              const Text('Edit Profile'),
            ],
          ),
          content: SizedBox(
            width: 300,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Profile Picture Section
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.3),
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          backgroundImage: _selectedImage != null
                              ? FileImage(_selectedImage!)
                              : _currentProfileImagePath != null
                              ? FileImage(File(_currentProfileImagePath!))
                              : null,
                          child:
                              _selectedImage == null &&
                                  _currentProfileImagePath == null
                              ? Text(
                                  _nameController.text.isNotEmpty
                                      ? _nameController.text[0].toUpperCase()
                                      : 'S',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () =>
                              _showImagePickerOptions(context, setDialogState),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Name Field
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.person),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    onChanged: (value) {
                      setDialogState(() {}); // Update avatar letter
                    },
                  ),

                  const SizedBox(height: 16),

                  // Info Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.info.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.info,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Changes will be reflected across the app',
                            style: TextStyle(
                              color: AppColors.info,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _nameController.clear();
                _selectedImage = null;
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            ElevatedButton(
              onPressed: () => _saveProfileChanges(context, user),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.lock, color: AppColors.warning),
            const SizedBox(width: 12),
            const Text('Change Password'),
          ],
        ),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _currentPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirm New Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.lock),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton(
            onPressed: () => _handlePasswordChange(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Change Password'),
          ),
        ],
      ),
    );
  }

  void _showPrivacySettingsDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.privacy_tip, color: AppColors.info),
            const SizedBox(width: 12),
            const Text('Privacy Settings'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.visibility, color: AppColors.info),
              title: const Text('Profile Visibility'),
              subtitle: const Text('Public'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showProfileVisibilityDialog(context, theme),
            ),
            ListTile(
              leading: Icon(Icons.location_on, color: AppColors.warning),
              title: const Text('Location Sharing'),
              subtitle: const Text('Enabled'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showLocationSettingsDialog(context, theme),
            ),
            ListTile(
              leading: Icon(Icons.data_usage, color: AppColors.success),
              title: const Text('Data Usage'),
              subtitle: const Text('Manage data preferences'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showDataUsageDialog(context, theme),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close', style: TextStyle(color: AppColors.info)),
          ),
        ],
      ),
    );
  }

  void _show2FADialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.security, color: AppColors.success),
            const SizedBox(width: 12),
            const Text('Two-Factor Authentication'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(Icons.shield, color: AppColors.success, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Secure Your Account',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add an extra layer of security to your account with 2FA',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.sms, color: AppColors.info),
              title: const Text('SMS Authentication'),
              subtitle: const Text('Get codes via text message'),
              onTap: () => _setup2FASMS(context),
            ),
            ListTile(
              leading: Icon(Icons.phone_android, color: AppColors.primary),
              title: const Text('Authenticator App'),
              subtitle: const Text('Use Google Authenticator or similar'),
              onTap: () => _setup2FAApp(context),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close', style: TextStyle(color: AppColors.success)),
          ),
        ],
      ),
    );
  }

  void _showHelpCenterDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.help_center, color: AppColors.primary),
            const SizedBox(width: 12),
            const Text('Help Center'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.quiz, color: AppColors.info),
              title: const Text('FAQ'),
              subtitle: const Text('Frequently asked questions'),
              onTap: () => _showFAQDialog(context, theme),
            ),
            ListTile(
              leading: Icon(Icons.video_library, color: AppColors.warning),
              title: const Text('Video Tutorials'),
              subtitle: const Text('Learn how to use the app'),
              onTap: () => _showTutorialsDialog(context, theme),
            ),
            ListTile(
              leading: Icon(Icons.contact_support, color: AppColors.success),
              title: const Text('Contact Support'),
              subtitle: const Text('Get in touch with our team'),
              onTap: () => _showContactSupportDialog(context, theme),
            ),
            ListTile(
              leading: Icon(Icons.live_help, color: AppColors.error),
              title: const Text('Live Chat'),
              subtitle: const Text('Chat with support agent'),
              onTap: () => _startLiveChat(context),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showReportIssueDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.bug_report, color: AppColors.error),
            const SizedBox(width: 12),
            const Text('Report Issue'),
          ],
        ),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Issue Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.category),
                ),
                items: const [
                  DropdownMenuItem(value: 'bug', child: Text('Bug Report')),
                  DropdownMenuItem(
                    value: 'feature',
                    child: Text('Feature Request'),
                  ),
                  DropdownMenuItem(
                    value: 'performance',
                    child: Text('Performance Issue'),
                  ),
                  DropdownMenuItem(value: 'ui', child: Text('UI/UX Problem')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) {},
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _issueController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Describe the issue',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.description),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton(
            onPressed: () => _submitIssueReport(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Submit Report'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.school, color: AppColors.primary),
            const SizedBox(width: 12),
            const Text('About Acadify'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Acadify School Management System'),
            const SizedBox(height: 8),
            Text('Version: 1.0.0'),
            const SizedBox(height: 8),
            Text('Built with Flutter & ❤️'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  // Helper Methods
  void _showImagePickerOptions(
    BuildContext context,
    StateSetter setDialogState,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Profile Picture'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.of(context).pop();
                await _pickImage(ImageSource.camera, setDialogState);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: AppColors.info),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.of(context).pop();
                await _pickImage(ImageSource.gallery, setDialogState);
              },
            ),
            if (_selectedImage != null || _currentProfileImagePath != null)
              ListTile(
                leading: Icon(Icons.delete, color: AppColors.error),
                title: const Text('Remove Photo'),
                onTap: () {
                  Navigator.of(context).pop();
                  setDialogState(() {
                    _selectedImage = null;
                    _currentProfileImagePath = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(
    ImageSource source,
    StateSetter setDialogState,
  ) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setDialogState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      _showSnackBar('Failed to pick image: ${e.toString()}', AppColors.error);
    }
  }

  void _saveProfileChanges(BuildContext context, User? user) async {
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Name cannot be empty', AppColors.error);
      return;
    }

    try {
      // Update profile image in provider if selected
      if (_selectedImage != null) {
        await ref
            .read(profileProvider.notifier)
            .updateProfileImage(_selectedImage!.path);
      }

      // Update user name in provider
      if (_nameController.text.trim() != user?.name) {
        await ref
            .read(profileProvider.notifier)
            .updateUserName(_nameController.text.trim());
      }

      // Update UI state
      setState(() {
        _currentProfileImagePath =
            _selectedImage?.path ?? _currentProfileImagePath;
      });

      _nameController.clear();
      _selectedImage = null;
      Navigator.of(context).pop();

      _showSnackBar('Profile updated successfully!', AppColors.success);
    } catch (e) {
      _showSnackBar('Failed to save profile changes', AppColors.error);
    }
  }

  void _handlePasswordChange(BuildContext context) {
    if (_currentPasswordController.text.isEmpty ||
        _newPasswordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showSnackBar('Please fill all fields', AppColors.error);
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showSnackBar('New passwords do not match', AppColors.error);
      return;
    }

    if (_newPasswordController.text.length < 6) {
      _showSnackBar('Password must be at least 6 characters', AppColors.error);
      return;
    }

    // Clear controllers
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();

    Navigator.of(context).pop();
    _showSnackBar('Password changed successfully!', AppColors.success);
  }

  void _submitIssueReport(BuildContext context) {
    if (_issueController.text.isEmpty) {
      _showSnackBar('Please describe the issue', AppColors.error);
      return;
    }

    _issueController.clear();
    Navigator.of(context).pop();
    _showSnackBar('Issue reported successfully!', AppColors.success);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Privacy Settings Helper Methods
  void _showProfileVisibilityDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile Visibility'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('Public'),
              value: 'public',
              groupValue: 'public',
              onChanged: (value) {
                Navigator.of(context).pop();
                _showSnackBar('Profile visibility updated', AppColors.success);
              },
            ),
            RadioListTile(
              title: const Text('Friends Only'),
              value: 'friends',
              groupValue: 'public',
              onChanged: (value) {
                Navigator.of(context).pop();
                _showSnackBar('Profile visibility updated', AppColors.success);
              },
            ),
            RadioListTile(
              title: const Text('Private'),
              value: 'private',
              groupValue: 'public',
              onChanged: (value) {
                Navigator.of(context).pop();
                _showSnackBar('Profile visibility updated', AppColors.success);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationSettingsDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Settings'),
        content: const Text(
          'Location sharing helps provide relevant content and services.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showSnackBar('Location sharing disabled', AppColors.warning);
            },
            child: const Text('Disable'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showSnackBar('Location sharing enabled', AppColors.success);
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showDataUsageDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Data Usage'),
        content: const Text('Manage how the app uses your data and storage.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showSnackBar('Data usage preferences updated', AppColors.info);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // 2FA Setup Methods
  void _setup2FASMS(BuildContext context) {
    Navigator.of(context).pop();
    _showSnackBar('SMS 2FA setup initiated', AppColors.success);
  }

  void _setup2FAApp(BuildContext context) {
    Navigator.of(context).pop();
    _showSnackBar('Authenticator app setup initiated', AppColors.success);
  }

  // Help Center Methods
  void _showFAQDialog(BuildContext context, ThemeData theme) {
    final faqs = [
      {
        'q': 'How do I reset my password?',
        'a': 'Go to Settings > Change Password',
      },
      {'q': 'How do I view my grades?', 'a': 'Navigate to Exams > Results tab'},
      {
        'q': 'How do I check my timetable?',
        'a': 'Use the Timetable tab in bottom navigation',
      },
      {
        'q': 'How do I submit assignments?',
        'a': 'Go to Homework section and click on assignment',
      },
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Frequently Asked Questions'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: faqs.length,
            itemBuilder: (context, index) {
              final faq = faqs[index];
              return ExpansionTile(
                title: Text(faq['q']!),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(faq['a']!),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTutorialsDialog(BuildContext context, ThemeData theme) {
    final tutorials = [
      'Getting Started with Acadify',
      'Navigation Basics',
      'Viewing Your Timetable',
      'Checking Grades and Results',
      'Managing Homework',
      'Profile Settings',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Video Tutorials'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: tutorials.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: Icon(Icons.play_circle, color: AppColors.primary),
                title: Text(tutorials[index]),
                onTap: () {
                  Navigator.of(context).pop();
                  _showSnackBar('Opening tutorial...', AppColors.info);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showContactSupportDialog(BuildContext context, ThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.email, color: AppColors.primary),
              title: const Text('Email Support'),
              subtitle: const Text('support@acadify.com'),
              onTap: () {
                Navigator.of(context).pop();
                _showSnackBar('Opening email client...', AppColors.info);
              },
            ),
            ListTile(
              leading: Icon(Icons.phone, color: AppColors.success),
              title: const Text('Phone Support'),
              subtitle: const Text('+1 (555) 123-4567'),
              onTap: () {
                Navigator.of(context).pop();
                _showSnackBar('Calling support...', AppColors.info);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _startLiveChat(BuildContext context) {
    _showSnackBar('Starting live chat...', AppColors.success);
  }
}
