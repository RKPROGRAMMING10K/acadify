import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme.dart';
import '../../models/attendance_models.dart';
import '../../providers/attendance_provider.dart';
import '../../widgets/profile_avatar.dart';

class TeacherAttendanceScreen extends ConsumerStatefulWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  ConsumerState<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState
    extends ConsumerState<TeacherAttendanceScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    // Set initial selected date
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedAttendanceDateProvider.notifier).state = _selectedDay;
    });
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: _buildAppBar(context, theme),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: PageView(
            controller: _pageController,
            onPageChanged: (page) {
              setState(() {
                _currentPage = page;
              });
            },
            children: [
              _buildCalendarPage(context, theme),
              _buildAttendancePage(context, theme),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context, theme),
      floatingActionButton: _buildFAB(context, theme),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ThemeData theme) {
    final selectedClass = ref.watch(selectedClassProvider);

    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.teacherColor,
              AppColors.teacherColor.withOpacity(0.8),
              AppColors.success.withOpacity(0.6),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.teacherColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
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
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.fact_check_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentPage == 0 ? 'Select Class & Date' : 'Mark Attendance',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  selectedClass?.displayName ?? 'Choose class to continue',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarPage(BuildContext context, ThemeData theme) {
    final teacherClasses = ref.watch(teacherClassesProvider);
    final selectedClass = ref.watch(selectedClassProvider);
    final attendanceHistory = ref.watch(attendanceHistoryProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Calendar Section
          _buildCalendarSection(context, theme, attendanceHistory),

          const SizedBox(height: 24),

          // Class Selection
          _buildClassSelectionSection(
            context,
            theme,
            teacherClasses,
            selectedClass,
          ),

          const SizedBox(height: 100), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildAttendancePage(BuildContext context, ThemeData theme) {
    final currentSession = ref.watch(currentAttendanceSessionProvider);
    final selectedClass = ref.watch(selectedClassProvider);

    if (selectedClass == null) {
      return _buildSelectClassPrompt(context, theme);
    }

    return Column(
      children: [
        // Real-time Analytics Header
        _buildAnalyticsHeader(context, theme, currentSession, selectedClass),

        // Students List
        Expanded(
          child: _buildStudentsList(
            context,
            theme,
            selectedClass,
            currentSession,
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarSection(
    BuildContext context,
    ThemeData theme,
    List<AttendanceSession> history,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.teacherColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.teacherColor.withOpacity(0.1),
                  AppColors.teacherColor.withOpacity(0.05),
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
                    color: AppColors.teacherColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.calendar_today,
                    color: AppColors.teacherColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Attendance Calendar',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.teacherColor,
                        ),
                      ),
                      Text(
                        _formatDate(_selectedDay),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Calendar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TableCalendar<AttendanceSession>(
              firstDay: DateTime.utc(2024, 1, 1),
              lastDay: DateTime.utc(2025, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: _calendarFormat,
              eventLoader: (day) => _getSessionsForDay(day, history),
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                weekendTextStyle: TextStyle(color: Colors.grey.shade600),
                defaultTextStyle: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
                selectedTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                todayTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                selectedDecoration: BoxDecoration(
                  color: AppColors.teacherColor,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: AppColors.info,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 3,
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  color: AppColors.teacherColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                formatButtonTextStyle: TextStyle(
                  color: AppColors.teacherColor,
                  fontWeight: FontWeight.w600,
                ),
                titleTextStyle:
                    theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ) ??
                    const TextStyle(),
              ),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                ref.read(selectedAttendanceDateProvider.notifier).state =
                    selectedDay;

                // Check if there's existing attendance for this day
                _checkExistingAttendance(selectedDay);
              },
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassSelectionSection(
    BuildContext context,
    ThemeData theme,
    List<SchoolClass> classes,
    SchoolClass? selectedClass,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.info.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.info.withOpacity(0.1),
                  AppColors.info.withOpacity(0.05),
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
                    color: AppColors.info.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.class_, color: AppColors.info, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Classes',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.info,
                        ),
                      ),
                      Text(
                        selectedClass?.displayName ??
                            'Select a class to mark attendance',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Classes Grid
          Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: classes.length,
              itemBuilder: (context, index) {
                final schoolClass = classes[index];
                final isSelected = selectedClass?.id == schoolClass.id;
                return _buildClassCard(context, theme, schoolClass, isSelected);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassCard(
    BuildContext context,
    ThemeData theme,
    SchoolClass schoolClass,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () {
        ref.read(selectedClassProvider.notifier).state = schoolClass;
        ref.read(currentAttendanceSessionProvider.notifier).clearSession();

        // Check for existing attendance
        _checkExistingAttendance(_selectedDay);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? [AppColors.info, AppColors.info.withOpacity(0.8)]
                : [Colors.white, Colors.grey.shade50],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.info : Colors.grey.shade200,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.info.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12), // Reduced padding
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8), // Reduced icon padding
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8), // Smaller radius
                ),
                child: Icon(
                  Icons.school,
                  color: isSelected ? Colors.white : AppColors.info,
                  size: 20, // Smaller icon
                ),
              ),
              const SizedBox(height: 8), // Reduced spacing
              Flexible(
                child: Text(
                  '${schoolClass.name}-${schoolClass.section}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    // Smaller text
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2), // Reduced spacing
              Flexible(
                child: Text(
                  schoolClass.subject,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? Colors.white.withOpacity(0.9)
                        : theme.colorScheme.onSurface.withOpacity(0.6),
                    fontSize: 10, // Smaller font
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 6), // Reduced spacing
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ), // Smaller padding
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6), // Smaller radius
                ),
                child: Text(
                  '${schoolClass.students.length} students',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isSelected ? Colors.white : AppColors.info,
                    fontWeight: FontWeight.w600,
                    fontSize: 9, // Smaller font
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsHeader(
    BuildContext context,
    ThemeData theme,
    AttendanceSession? session,
    SchoolClass selectedClass,
  ) {
    final totalStudents = selectedClass.students.length;
    final presentCount = session?.presentCount ?? 0;
    final absentCount = session?.absentCount ?? 0;
    final leaveCount = session?.leaveCount ?? 0;
    final markedCount = session?.records.length ?? 0;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Class Info
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.groups,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedClass.displayName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_formatDate(_selectedDay)} • ${selectedClass.timeSlot}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                if (session?.isSubmitted == true)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Submitted',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 20),

            // Real-time Analytics
            Row(
              children: [
                Expanded(
                  child: _buildAnalyticCard(
                    'Present',
                    '$presentCount/$totalStudents',
                    AppColors.success,
                    Icons.check_circle,
                    theme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildAnalyticCard(
                    'Absent',
                    '$absentCount/$totalStudents',
                    AppColors.error,
                    Icons.cancel,
                    theme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildAnalyticCard(
                    'Leave',
                    '$leaveCount/$totalStudents',
                    AppColors.warning,
                    Icons.time_to_leave,
                    theme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildAnalyticCard(
                    'Total',
                    '$markedCount/$totalStudents',
                    Colors.white,
                    Icons.fact_check,
                    theme,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticCard(
    String label,
    String count,
    Color color,
    IconData icon,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            count,
            style: theme.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.8),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentsList(
    BuildContext context,
    ThemeData theme,
    SchoolClass selectedClass,
    AttendanceSession? session,
  ) {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.grey.shade100, Colors.grey.shade50],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.people, color: Colors.grey.shade600),
                const SizedBox(width: 12),
                Text(
                  'Student List (${selectedClass.students.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
                const Spacer(),
                if (session != null && session.records.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${session.records.length} marked',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Students
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: selectedClass.students.length,
              itemBuilder: (context, index) {
                final student = selectedClass.students[index];
                final record = session?.records[student.id];
                return _buildStudentCard(
                  context,
                  theme,
                  student,
                  record,
                  index,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(
    BuildContext context,
    ThemeData theme,
    Student student,
    AttendanceRecord? record,
    int index,
  ) {
    Color? statusColor;
    IconData? statusIcon;
    String? statusText;

    if (record != null) {
      switch (record.status) {
        case AttendanceStatus.present:
          statusColor = AppColors.success;
          statusIcon = Icons.check_circle;
          statusText = 'Present';
          break;
        case AttendanceStatus.absent:
          statusColor = AppColors.error;
          statusIcon = Icons.cancel;
          statusText = 'Absent';
          break;
        case AttendanceStatus.leave:
          statusColor = AppColors.warning;
          statusIcon = Icons.time_to_leave;
          statusText = 'Leave';
          break;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: record != null
            ? statusColor!.withOpacity(0.05)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: record != null
              ? statusColor!.withOpacity(0.2)
              : Colors.grey.shade200,
          width: record != null ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Student Avatar
            ProfileAvatar(
              name: student.name,
              size: 45,
              backgroundColor: record != null
                  ? statusColor!.withOpacity(0.1)
                  : Colors.grey.shade200,
            ),
            const SizedBox(width: 16),

            // Student Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: record != null
                          ? statusColor
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Roll No: ${student.rollNumber}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  // Show reason if available and not present
                  if (record != null &&
                      record.reason != null &&
                      record.status != AttendanceStatus.present) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor!.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: statusColor.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Reason: ${record.reason}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: statusColor.withOpacity(0.8),
                          fontStyle: FontStyle.italic,
                          fontSize: 10,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Status or Action Buttons
            if (record != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      statusText!,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _changeAttendance(student),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.edit,
                    color: Colors.grey.shade600,
                    size: 18,
                  ),
                ),
              ),
            ] else ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildQuickButton(
                    Icons.check_circle,
                    AppColors.success,
                    () => _markAttendance(student, AttendanceStatus.present),
                  ),
                  const SizedBox(width: 8),
                  _buildQuickButton(
                    Icons.cancel,
                    AppColors.error,
                    () => _markAttendance(student, AttendanceStatus.absent),
                  ),
                  const SizedBox(width: 8),
                  _buildQuickButton(
                    Icons.time_to_leave,
                    AppColors.warning,
                    () => _markAttendance(student, AttendanceStatus.leave),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickButton(IconData icon, Color color, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Widget _buildSelectClassPrompt(BuildContext context, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.arrow_back, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 24),
          Text(
            'Please Select a Class',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Go back to the previous page to select a class and date.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentPage,
        onTap: (index) {
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.teacherColor,
        unselectedItemColor: Colors.grey.shade600,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Calendar & Classes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check),
            label: 'Mark Attendance',
          ),
        ],
      ),
    );
  }

  Widget? _buildFAB(BuildContext context, ThemeData theme) {
    final currentSession = ref.watch(currentAttendanceSessionProvider);
    final selectedClass = ref.watch(selectedClassProvider);

    if (_currentPage == 1 &&
        currentSession != null &&
        !currentSession.isSubmitted &&
        currentSession.records.isNotEmpty) {
      return FloatingActionButton.extended(
        onPressed: () => _submitAttendance(context),
        backgroundColor: AppColors.success,
        icon: const Icon(Icons.send, color: Colors.white),
        label: Text(
          'Submit (${currentSession.records.length})',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else if (_currentPage == 0 && selectedClass != null) {
      return FloatingActionButton.extended(
        onPressed: () {
          // Start or continue attendance session
          final existingSession = ref.read(currentAttendanceSessionProvider);
          if (existingSession == null) {
            ref
                .read(currentAttendanceSessionProvider.notifier)
                .startSession(selectedClass, _selectedDay);
          }
          _pageController.animateToPage(
            1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        backgroundColor: AppColors.teacherColor,
        icon: const Icon(Icons.arrow_forward, color: Colors.white),
        label: const Text(
          'Mark Attendance',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      );
    }
    return null;
  }

  // Helper Methods
  String _formatDate(DateTime date) {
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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  List<AttendanceSession> _getSessionsForDay(
    DateTime day,
    List<AttendanceSession> history,
  ) {
    return history
        .where(
          (session) =>
              session.date.year == day.year &&
              session.date.month == day.month &&
              session.date.day == day.day,
        )
        .toList();
  }

  void _checkExistingAttendance(DateTime date) {
    final selectedClass = ref.read(selectedClassProvider);
    if (selectedClass == null) return;

    final history = ref.read(attendanceHistoryProvider);
    final existingSession = history
        .where(
          (session) =>
              session.classId == selectedClass.id &&
              session.date.year == date.year &&
              session.date.month == date.month &&
              session.date.day == date.day,
        )
        .firstOrNull;

    if (existingSession != null) {
      // Load existing session - we need to add a method to the notifier
      // For now, we'll recreate the session
      final selectedClass = ref.read(selectedClassProvider);
      if (selectedClass != null) {
        ref
            .read(currentAttendanceSessionProvider.notifier)
            .startSession(selectedClass, date);

        // Mark existing attendance records
        for (final record in existingSession.records.values) {
          ref
              .read(currentAttendanceSessionProvider.notifier)
              .markAttendance(
                record.studentId,
                record.status,
                reason: record.reason,
              );
        }

        if (existingSession.isSubmitted) {
          ref
              .read(currentAttendanceSessionProvider.notifier)
              .submitAttendance();
        }
      }
    }
  }

  void _markAttendance(Student student, AttendanceStatus status) {
    if (status == AttendanceStatus.absent || status == AttendanceStatus.leave) {
      _showReasonDialog(student, status);
    } else {
      // For present, directly mark without reason
      _markWithReason(student, status, null);
    }
  }

  void _markWithReason(
    Student student,
    AttendanceStatus status,
    String? reason,
  ) {
    // Ensure session exists
    final selectedClass = ref.read(selectedClassProvider);
    if (selectedClass != null) {
      final currentSession = ref.read(currentAttendanceSessionProvider);
      if (currentSession == null) {
        ref
            .read(currentAttendanceSessionProvider.notifier)
            .startSession(selectedClass, _selectedDay);
      }
    }

    ref
        .read(currentAttendanceSessionProvider.notifier)
        .markAttendance(student.id, status, reason: reason);
  }

  void _showReasonDialog(Student student, AttendanceStatus status) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false, // Prevent closing by tapping outside
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    (status == AttendanceStatus.absent
                            ? AppColors.error
                            : AppColors.warning)
                        .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                status == AttendanceStatus.absent
                    ? Icons.cancel
                    : Icons.time_to_leave,
                color: status == AttendanceStatus.absent
                    ? AppColors.error
                    : AppColors.warning,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    status == AttendanceStatus.absent
                        ? 'Mark as Absent'
                        : 'Mark as Leave',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    student.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please write the reason for ${status == AttendanceStatus.absent ? 'absence' : 'leave'}:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: reasonController,
                decoration: InputDecoration(
                  hintText: 'Enter the reason for ${status.name}...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: const EdgeInsets.all(16),
                ),
                maxLines: 3,
                minLines: 2,
                textInputAction: TextInputAction.done,
                autofocus: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.isNotEmpty) {
                Navigator.of(context).pop();
                _markWithReason(student, status, reason);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: status == AttendanceStatus.absent
                  ? AppColors.error
                  : AppColors.warning,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Submit',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _changeAttendance(Student student) {
    final currentRecord = ref
        .read(currentAttendanceSessionProvider.notifier)
        .getAttendanceForStudent(student.id);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Change Status - ${student.name}',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (currentRecord != null) ...[
              const SizedBox(height: 12),
              Text(
                'Current: ${currentRecord.status.name.toUpperCase()}',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildStatusButton(
                    'Present',
                    Icons.check_circle,
                    AppColors.success,
                    () {
                      Navigator.pop(context);
                      _markAttendance(student, AttendanceStatus.present);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatusButton(
                    'Absent',
                    Icons.cancel,
                    AppColors.error,
                    () {
                      Navigator.pop(context);
                      _markAttendance(student, AttendanceStatus.absent);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatusButton(
                    'Leave',
                    Icons.time_to_leave,
                    AppColors.warning,
                    () {
                      Navigator.pop(context);
                      _markAttendance(student, AttendanceStatus.leave);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ref
                      .read(currentAttendanceSessionProvider.notifier)
                      .removeAttendance(student.id);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey.shade600,
                  side: BorderSide(color: Colors.grey.shade300),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Remove Status'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
      child: Column(
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _submitAttendance(BuildContext context) async {
    final session = ref.read(currentAttendanceSessionProvider);
    if (session == null) return;

    final selectedClass = ref.read(selectedClassProvider);
    if (selectedClass == null) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final success = await ref
        .read(currentAttendanceSessionProvider.notifier)
        .submitAttendance();

    Navigator.of(context).pop(); // Close loading

    if (success) {
      // Add to history
      ref.read(attendanceHistoryProvider.notifier).addSession(session);

      // Show success dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success),
              const SizedBox(width: 12),
              const Text('Success!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Attendance submitted successfully for ${session.className}',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Present:'),
                        Text('${session.presentCount}'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Absent:'),
                        Text('${session.absentCount}'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Leave:'),
                        Text('${session.leaveCount}'),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:'),
                        Text(
                          '${session.records.length}/${selectedClass.students.length}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Go back to calendar page
                _pageController.animateToPage(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
              ),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to submit attendance. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
