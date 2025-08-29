import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Attendance Stats
              _buildAttendanceStats(theme),

              const SizedBox(height: 24),

              // Calendar Section
              _buildCalendarSection(theme),

              const SizedBox(height: 24),

              // Today's Attendance Details
              _buildTodayAttendanceDetails(theme),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ThemeData theme) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.success,
              AppColors.success.withOpacity(0.8),
              AppColors.info.withOpacity(0.6),
            ],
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
      title: Text(
        'Attendance',
        style: theme.textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16, left: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.white),
            onPressed: () => _showMonthlyStats(context),
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceStats(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Overall',
            '92%',
            Icons.trending_up,
            AppColors.success,
            theme,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'This Month',
            '88%',
            Icons.calendar_today,
            AppColors.info,
            theme,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'This Week',
            '95%',
            Icons.access_time,
            AppColors.primary,
            theme,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String percentage,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            percentage,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarSection(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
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
                  AppColors.success.withOpacity(0.1),
                  AppColors.success.withOpacity(0.05),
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
                    color: AppColors.success.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.event_available,
                    color: AppColors.success,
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
                          color: AppColors.success,
                        ),
                      ),
                      Text(
                        'Green: Present • Red: Absent • Gray: No Class',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TableCalendar<Map<String, dynamic>>(
              firstDay: DateTime.utc(2024, 1, 1),
              lastDay: DateTime.utc(2025, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: _calendarFormat,
              eventLoader: _getEventsForDay,
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                weekendTextStyle: TextStyle(color: Colors.grey.shade600),
                holidayTextStyle: TextStyle(color: Colors.red.shade400),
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
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: AppColors.info,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: AppColors.warning,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 1,
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                formatButtonTextStyle: TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  return _buildCalendarDay(day, theme, false, false);
                },
                todayBuilder: (context, day, focusedDay) {
                  return _buildCalendarDay(day, theme, true, false);
                },
                selectedBuilder: (context, day, focusedDay) {
                  return _buildCalendarDay(day, theme, false, true);
                },
              ),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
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

  Widget _buildCalendarDay(
    DateTime day,
    ThemeData theme,
    bool isToday,
    bool isSelected,
  ) {
    final attendanceData = _getAttendanceForDay(day);
    Color? backgroundColor;
    Color? textColor;

    if (isSelected) {
      backgroundColor = AppColors.primary;
      textColor = Colors.white;
    } else if (isToday) {
      backgroundColor = AppColors.info;
      textColor = Colors.white;
    } else if (attendanceData != null) {
      if (attendanceData['status'] == 'present') {
        backgroundColor = AppColors.success.withOpacity(0.2);
        textColor = AppColors.success;
      } else if (attendanceData['status'] == 'absent') {
        backgroundColor = AppColors.error.withOpacity(0.2);
        textColor = AppColors.error;
      } else {
        backgroundColor = Colors.grey.withOpacity(0.1);
        textColor = Colors.grey.shade600;
      }
    } else {
      textColor = theme.colorScheme.onSurface;
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: attendanceData != null
              ? (attendanceData['status'] == 'present'
                    ? AppColors.success
                    : attendanceData['status'] == 'absent'
                    ? AppColors.error
                    : Colors.grey)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildTodayAttendanceDetails(ThemeData theme) {
    final selectedAttendance = _getAttendanceDetailsForDay(_selectedDay);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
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
                  AppColors.primary.withOpacity(0.1),
                  AppColors.primary.withOpacity(0.05),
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
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.event_note,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatSelectedDate(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        'Attendance Details',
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
          if (selectedAttendance.isEmpty)
            Container(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  Icon(Icons.event_busy, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    'No classes on this day',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: selectedAttendance.length,
              itemBuilder: (context, index) {
                final subject = selectedAttendance[index];
                return _buildSubjectAttendanceItem(subject, theme, index);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSubjectAttendanceItem(
    Map<String, dynamic> subject,
    ThemeData theme,
    int index,
  ) {
    final isPresent = subject['status'] == 'present';
    final color = isPresent ? AppColors.success : AppColors.error;

    return Container(
      margin: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: index == 2 ? 20 : 12,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPresent ? Icons.check_circle : Icons.cancel,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject['subject'] as String,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${subject['time']} • ${subject['professor']}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                if (!isPresent && subject['reason'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Reason: ${subject['reason']}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.error.withOpacity(0.8),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isPresent ? 'Present' : 'Absent',
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    return _getAttendanceDetailsForDay(day);
  }

  Map<String, dynamic>? _getAttendanceForDay(DateTime day) {
    // Sample attendance data - in a real app, this would come from an API
    final attendanceData = <DateTime, Map<String, dynamic>>{
      DateTime(2025, 8, 20): {'status': 'present'},
      DateTime(2025, 8, 21): {'status': 'present'},
      DateTime(2025, 8, 22): {'status': 'absent'},
      DateTime(2025, 8, 23): {'status': 'present'},
      DateTime(2025, 8, 24): {'status': 'present'},
      DateTime(2025, 8, 25): {'status': 'present'},
      DateTime(2025, 8, 26): {'status': 'absent'},
      DateTime(2025, 8, 27): {'status': 'present'},
      DateTime(2025, 8, 28): {'status': 'present'},
    };

    final normalizedDay = DateTime(day.year, day.month, day.day);
    return attendanceData[normalizedDay];
  }

  List<Map<String, dynamic>> _getAttendanceDetailsForDay(DateTime day) {
    // Sample detailed attendance data
    final attendanceDetails = <DateTime, List<Map<String, dynamic>>>{
      DateTime(2025, 8, 25): [
        {
          'subject': 'Mathematics',
          'time': '9:00 - 10:00 AM',
          'professor': 'Dr. Smith',
          'status': 'present',
        },
        {
          'subject': 'Physics',
          'time': '11:00 - 12:00 PM',
          'professor': 'Prof. Johnson',
          'status': 'present',
        },
        {
          'subject': 'Chemistry',
          'time': '2:00 - 3:00 PM',
          'professor': 'Dr. Wilson',
          'status': 'present',
        },
      ],
      DateTime(2025, 8, 22): [
        {
          'subject': 'English Literature',
          'time': '10:00 - 11:00 AM',
          'professor': 'Ms. Davis',
          'status': 'absent',
          'reason': 'Medical appointment',
        },
        {
          'subject': 'History',
          'time': '1:00 - 2:00 PM',
          'professor': 'Prof. Brown',
          'status': 'present',
        },
      ],
      DateTime(2025, 8, 26): [
        {
          'subject': 'Computer Science',
          'time': '9:00 - 10:00 AM',
          'professor': 'Dr. Anderson',
          'status': 'absent',
          'reason': 'Family emergency',
        },
        {
          'subject': 'Biology',
          'time': '11:00 - 12:00 PM',
          'professor': 'Prof. Taylor',
          'status': 'present',
        },
      ],
    };

    final normalizedDay = DateTime(day.year, day.month, day.day);
    return attendanceDetails[normalizedDay] ?? [];
  }

  String _formatSelectedDate() {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[_selectedDay.month - 1]} ${_selectedDay.day}, ${_selectedDay.year}';
  }

  void _showMonthlyStats(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.bar_chart, color: AppColors.info),
            const SizedBox(width: 12),
            const Text('Monthly Stats'),
          ],
        ),
        content: const Text(
          'Monthly attendance statistics feature is under development and will be available soon!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: AppColors.success),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
