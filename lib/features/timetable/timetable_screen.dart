import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late TabController _tabController;

  DateTime _selectedDate = DateTime.now();
  final PageController _weekPageController = PageController();
  int _currentWeekOffset = 0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _tabController = TabController(length: 2, vsync: this);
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
    _tabController.dispose();
    _weekPageController.dispose();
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
        child: Column(
          children: [
            // Tab Bar
            _buildTabBar(theme),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDailyTimetableTab(theme),
                  _buildWeeklyTimetableTab(theme),
                ],
              ),
            ),
          ],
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
              AppColors.secondary,
              AppColors.secondary.withOpacity(0.8),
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
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.schedule, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Timetable',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Class Schedule',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.today, color: Colors.white),
            onPressed: () => _goToToday(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppColors.secondary.withOpacity(0.8),
              AppColors.info.withOpacity(0.6),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey.shade600,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.today, size: 18),
                const SizedBox(width: 8),
                Text('Daily'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_view_week, size: 18),
                const SizedBox(width: 8),
                Text('Weekly'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTimetableTab(ThemeData theme) {
    return Column(
      children: [
        // Date Selector
        _buildDateSelector(theme),

        // Daily Schedule
        Expanded(child: _buildDailySchedule(theme)),
      ],
    );
  }

  Widget _buildDateSelector(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(_selectedDate),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _changeWeek(-1),
                    icon: Icon(Icons.chevron_left, color: AppColors.secondary),
                  ),
                  IconButton(
                    onPressed: () => _changeWeek(1),
                    icon: Icon(Icons.chevron_right, color: AppColors.secondary),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, index) {
                final date = _getWeekStartDate().add(Duration(days: index));
                final isSelected = DateUtils.isSameDay(date, _selectedDate);
                final isToday = DateUtils.isSameDay(date, DateTime.now());

                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = date),
                  child: Container(
                    width: 50,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.secondary
                          : isToday
                          ? AppColors.secondary.withOpacity(0.2)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.secondary, width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('E').format(date),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isToday
                                ? AppColors.secondary
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('d').format(date),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isToday
                                ? AppColors.secondary
                                : Colors.grey.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailySchedule(ThemeData theme) {
    final classes = _getClassesForDay(_selectedDate.weekday);

    if (classes.isEmpty) {
      return _buildEmptyDayState(theme);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: classes.length,
      itemBuilder: (context, index) {
        final classData = classes[index];
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 300 + (index * 100)),
          curve: Curves.easeOutBack,
          builder: (context, animation, child) {
            return Transform.scale(
              scale: animation,
              child: _buildClassCard(classData, theme, index),
            );
          },
        );
      },
    );
  }

  Widget _buildClassCard(
    Map<String, dynamic> classData,
    ThemeData theme,
    int index,
  ) {
    final subject = classData['subject'] as String;
    final time = classData['time'] as String;
    final room = classData['room'] as String;
    final professor = classData['professor'] as String;
    final startHour = classData['startHour'] as int;
    final endHour = classData['endHour'] as int;

    final now = DateTime.now();
    final classStart = DateTime(now.year, now.month, now.day, startHour);
    final classEnd = DateTime(now.year, now.month, now.day, endHour);
    final isCurrentClass =
        now.isAfter(classStart) &&
        now.isBefore(classEnd) &&
        DateUtils.isSameDay(_selectedDate, now);

    final subjectColor = _getSubjectColor(subject);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isCurrentClass
            ? Border.all(color: AppColors.success, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: subjectColor.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Time Column
            Container(
              width: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: subjectColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${startHour.toString().padLeft(2, '0')}:00',
                          style: TextStyle(
                            color: subjectColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 12,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: subjectColor,
                        ),
                        Text(
                          '${endHour.toString().padLeft(2, '0')}:00',
                          style: TextStyle(
                            color: subjectColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isCurrentClass) ...[
                    const SizedBox(height: 8),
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
                        'NOW',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Class Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: subjectColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getSubjectIcon(subject),
                          color: subjectColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              professor,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.room, size: 14, color: AppColors.info),
                            const SizedBox(width: 4),
                            Text(
                              'Room $room',
                              style: TextStyle(
                                color: AppColors.info,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: subjectColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          time,
                          style: TextStyle(
                            color: subjectColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
  }

  Widget _buildWeeklyTimetableTab(ThemeData theme) {
    return Column(
      children: [
        // Week Navigator
        _buildWeekNavigator(theme),

        // Weekly Schedule Grid
        Expanded(child: _buildWeeklyScheduleGrid(theme)),
      ],
    );
  }

  Widget _buildWeekNavigator(ThemeData theme) {
    final weekStart = _getWeekStartDate();
    final weekEnd = weekStart.add(const Duration(days: 6));

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.secondary.withOpacity(0.1),
            AppColors.info.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => _changeWeek(-1),
            icon: Icon(Icons.chevron_left, color: AppColors.secondary),
          ),
          Column(
            children: [
              Text(
                'Week',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                '${DateFormat('MMM d').format(weekStart)} - ${DateFormat('MMM d').format(weekEnd)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () => _changeWeek(1),
            icon: Icon(Icons.chevron_right, color: AppColors.secondary),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyScheduleGrid(ThemeData theme) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final timeSlots = _getTimeSlots();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Header Row
          Container(
            height: 50,
            child: Row(
              children: [
                // Time column header
                Container(
                  width: 80,
                  alignment: Alignment.center,
                  child: Text(
                    'Time',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                // Day headers
                ...days.asMap().entries.map((entry) {
                  final index = entry.key;
                  final day = entry.value;
                  final date = _getWeekStartDate().add(Duration(days: index));
                  final isToday = DateUtils.isSameDay(date, DateTime.now());

                  return Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isToday
                            ? AppColors.secondary.withOpacity(0.1)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            day,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isToday
                                  ? AppColors.secondary
                                  : Colors.grey.shade700,
                            ),
                          ),
                          Text(
                            DateFormat('d').format(date),
                            style: TextStyle(
                              fontSize: 12,
                              color: isToday
                                  ? AppColors.secondary
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Schedule Grid
          ...timeSlots.map((timeSlot) {
            return Container(
              height: 80,
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  // Time column
                  Container(
                    width: 80,
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        timeSlot,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  // Day columns
                  ...List.generate(7, (dayIndex) {
                    final dayClasses = _getClassesForDay(dayIndex + 1);
                    final classForThisTime = dayClasses.firstWhere(
                      (cls) => cls['time'] == _convertTimeSlot(timeSlot),
                      orElse: () => <String, dynamic>{},
                    );

                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        child: classForThisTime.isNotEmpty
                            ? _buildWeeklyClassCell(classForThisTime, theme)
                            : Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildWeeklyClassCell(
    Map<String, dynamic> classData,
    ThemeData theme,
  ) {
    final subject = classData['subject'] as String;
    final room = classData['room'] as String;
    final subjectColor = _getSubjectColor(subject);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: subjectColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: subjectColor.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            subject,
            style: TextStyle(
              color: subjectColor,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            room,
            style: TextStyle(color: subjectColor.withOpacity(0.7), fontSize: 9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyDayState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.free_breakfast,
              size: 64,
              color: AppColors.secondary.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No classes today',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enjoy your free day!',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  // Helper Methods
  DateTime _getWeekStartDate() {
    final today = DateTime.now().add(Duration(days: _currentWeekOffset * 7));
    return today.subtract(Duration(days: today.weekday - 1));
  }

  void _changeWeek(int direction) {
    setState(() {
      _currentWeekOffset += direction;
      if (_tabController.index == 0) {
        // Update selected date for daily view
        _selectedDate = _selectedDate.add(Duration(days: direction * 7));
      }
    });
  }

  void _goToToday() {
    setState(() {
      _currentWeekOffset = 0;
      _selectedDate = DateTime.now();
    });
  }

  List<String> _getTimeSlots() {
    return [
      '9:00-10:00',
      '10:00-11:00',
      '11:00-12:00',
      '12:00-13:00',
      '13:00-14:00',
      '14:00-15:00',
      '15:00-16:00',
      '16:00-17:00',
    ];
  }

  String _convertTimeSlot(String timeSlot) {
    final parts = timeSlot.split('-');
    if (parts.length != 2) return timeSlot;

    final start = int.tryParse(parts[0].split(':')[0]) ?? 9;
    final end = int.tryParse(parts[1].split(':')[0]) ?? 10;

    final startAmPm = start >= 12 ? 'PM' : 'AM';
    final endAmPm = end >= 12 ? 'PM' : 'AM';
    final startHour = start > 12 ? start - 12 : (start == 0 ? 12 : start);
    final endHour = end > 12 ? end - 12 : (end == 0 ? 12 : end);

    return '$startHour:00 $startAmPm - $endHour:00 $endAmPm';
  }

  Color _getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return AppColors.primary;
      case 'physics':
        return AppColors.info;
      case 'chemistry':
        return AppColors.success;
      case 'biology':
        return AppColors.warning;
      case 'english literature':
      case 'english':
        return AppColors.error;
      case 'history':
        return Colors.brown;
      case 'computer science':
        return Colors.purple;
      case 'geography':
        return Colors.teal;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getSubjectIcon(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return Icons.calculate;
      case 'physics':
        return Icons.science;
      case 'chemistry':
        return Icons.biotech;
      case 'biology':
        return Icons.nature;
      case 'english literature':
      case 'english':
        return Icons.book;
      case 'history':
        return Icons.account_balance;
      case 'computer science':
        return Icons.computer;
      case 'geography':
        return Icons.public;
      default:
        return Icons.subject;
    }
  }

  // Sample timetable data
  List<Map<String, dynamic>> _getClassesForDay(int dayOfWeek) {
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
        {
          'subject': 'Biology',
          'time': '3:00 - 4:00 PM',
          'room': '306',
          'professor': 'Ms. Anderson',
          'startHour': 15,
          'endHour': 16,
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
        {
          'subject': 'Computer Science',
          'time': '2:00 - 3:00 PM',
          'room': 'Lab 1',
          'professor': 'Dr. Tech',
          'startHour': 14,
          'endHour': 15,
        },
      ],
      3: [
        // Wednesday
        {
          'subject': 'Mathematics',
          'time': '9:00 - 10:00 AM',
          'room': '101',
          'professor': 'Dr. Smith',
          'startHour': 9,
          'endHour': 10,
        },
        {
          'subject': 'Geography',
          'time': '11:00 - 12:00 PM',
          'room': '204',
          'professor': 'Prof. Earth',
          'startHour': 11,
          'endHour': 12,
        },
        {
          'subject': 'Physics',
          'time': '2:00 - 3:00 PM',
          'room': '203',
          'professor': 'Prof. Johnson',
          'startHour': 14,
          'endHour': 15,
        },
      ],
      4: [
        // Thursday
        {
          'subject': 'Chemistry',
          'time': '10:00 - 11:00 AM',
          'room': '305',
          'professor': 'Dr. Wilson',
          'startHour': 10,
          'endHour': 11,
        },
        {
          'subject': 'English Literature',
          'time': '12:00 - 1:00 PM',
          'room': '102',
          'professor': 'Ms. Davis',
          'startHour': 12,
          'endHour': 13,
        },
        {
          'subject': 'Biology',
          'time': '3:00 - 4:00 PM',
          'room': '306',
          'professor': 'Ms. Anderson',
          'startHour': 15,
          'endHour': 16,
        },
      ],
      5: [
        // Friday
        {
          'subject': 'Computer Science',
          'time': '9:00 - 10:00 AM',
          'room': 'Lab 1',
          'professor': 'Dr. Tech',
          'startHour': 9,
          'endHour': 10,
        },
        {
          'subject': 'History',
          'time': '11:00 - 12:00 PM',
          'room': '201',
          'professor': 'Prof. Brown',
          'startHour': 11,
          'endHour': 12,
        },
        {
          'subject': 'Mathematics',
          'time': '2:00 - 3:00 PM',
          'room': '101',
          'professor': 'Dr. Smith',
          'startHour': 14,
          'endHour': 15,
        },
      ],
      6: [
        // Saturday
        {
          'subject': 'Geography',
          'time': '10:00 - 11:00 AM',
          'room': '204',
          'professor': 'Prof. Earth',
          'startHour': 10,
          'endHour': 11,
        },
        {
          'subject': 'Physics',
          'time': '11:00 - 12:00 PM',
          'room': '203',
          'professor': 'Prof. Johnson',
          'startHour': 11,
          'endHour': 12,
        },
      ],
      7: [
        // Sunday - No classes
      ],
    };

    final daySchedule = timetable[dayOfWeek];
    if (daySchedule == null) return [];

    return daySchedule.cast<Map<String, dynamic>>();
  }
}
