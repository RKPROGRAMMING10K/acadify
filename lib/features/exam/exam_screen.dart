import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme.dart';

class ExamScreen extends StatefulWidget {
  final int initialTabIndex;

  const ExamScreen({super.key, this.initialTabIndex = 0});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late TabController _tabController;

  // Calendar state variables
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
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
                children: [_buildScheduleTab(theme), _buildResultsTab(theme)],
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
              AppColors.info,
              AppColors.info.withOpacity(0.8),
              AppColors.primary.withOpacity(0.6),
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
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exams',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Schedule & Results',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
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
            onPressed: () => _showCalendarView(context),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.grey.shade50, Colors.white],
              stops: const [0.0, 0.5, 1.0],
            ),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.1),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.info,
                  AppColors.info.withOpacity(0.9),
                  AppColors.primary.withOpacity(0.8),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.info.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.all(6),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey.shade600,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              letterSpacing: 0.3,
            ),
            splashFactory: NoSplash.splashFactory,
            overlayColor: MaterialStateProperty.all(Colors.transparent),
            tabs: [
              Tab(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.schedule, size: 18),
                      const SizedBox(width: 8),
                      const Text('Schedule'),
                    ],
                  ),
                ),
              ),
              Tab(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.analytics_outlined, size: 18),
                      const SizedBox(width: 8),
                      const Text('Results'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleTab(ThemeData theme) {
    final upcomingExams = _getUpcomingExams();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview Stats
          _buildScheduleStats(theme),

          const SizedBox(height: 24),

          // Section Title
          Text(
            'Upcoming Exams',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),

          const SizedBox(height: 16),

          // Exam List
          if (upcomingExams.isEmpty)
            _buildNoExamsCard(theme)
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: upcomingExams.length,
              itemBuilder: (context, index) {
                return _buildExamScheduleCard(
                  upcomingExams[index],
                  theme,
                  index,
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildResultsTab(ThemeData theme) {
    final examResults = _getExamResults();
    final groupedResults = _groupResultsByExamType(examResults);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall Performance
          _buildOverallPerformance(theme),

          const SizedBox(height: 24),

          // Section Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Exam Results',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              TextButton.icon(
                onPressed: () => _showDetailedGradeAnalysis(context),
                icon: Icon(Icons.analytics, color: AppColors.info, size: 18),
                label: Text(
                  'Analysis',
                  style: TextStyle(color: AppColors.info, fontSize: 14),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.info.withOpacity(0.1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Exam-wise Results List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: groupedResults.keys.length,
            itemBuilder: (context, index) {
              final examType = groupedResults.keys.elementAt(index);
              final examData = groupedResults[examType]!;
              return _buildExamResultCard(examType, examData, theme);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleStats(ThemeData theme) {
    final stats = _getScheduleStats();

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'This Week',
            '${stats['thisWeek']}',
            Icons.event_note,
            AppColors.warning,
            theme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Next Week',
            '${stats['nextWeek']}',
            Icons.schedule,
            AppColors.info,
            theme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'This Month',
            '${stats['thisMonth']}',
            Icons.calendar_month,
            AppColors.primary,
            theme,
          ),
        ),
      ],
    );
  }

  Widget _buildOverallPerformance(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.success.withOpacity(0.1),
            AppColors.success.withOpacity(0.05),
            Colors.white,
          ],
        ),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.trending_up,
                  color: AppColors.success,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall Performance',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Excellent progress this semester!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildPerformanceMetric(
                  'Average',
                  '87.5%',
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildPerformanceMetric(
                  'Best Score',
                  '98%',
                  AppColors.info,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildPerformanceMetric(
                  'Subjects',
                  '7/7',
                  AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String count,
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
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

  Widget _buildNoExamsCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.event_available, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No Upcoming Exams',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enjoy your study break! 📚',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamScheduleCard(
    Map<String, dynamic> exam,
    ThemeData theme,
    int index,
  ) {
    final isUrgent = _isExamUrgent(exam['date'] as String);
    final daysLeft = _getDaysUntilExam(exam['date'] as String);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isUrgent
                ? AppColors.error.withOpacity(0.1)
                : AppColors.info.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: isUrgent
              ? AppColors.error.withOpacity(0.2)
              : AppColors.info.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUrgent
                        ? AppColors.error.withOpacity(0.15)
                        : AppColors.info.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.quiz,
                    color: isUrgent ? AppColors.error : AppColors.info,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam['subject'] as String,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        exam['type'] as String,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isUrgent ? AppColors.error : AppColors.info,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isUrgent ? AppColors.error : AppColors.success,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    daysLeft == 0
                        ? 'Today'
                        : daysLeft == 1
                        ? 'Tomorrow'
                        : '$daysLeft days',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Details
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Text(
                  exam['date'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 20),
                Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  exam['time'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  'Room ${exam['room']}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 20),
                Icon(Icons.timer, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  exam['duration'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),

            if (exam['syllabus'] != null) ...[
              const SizedBox(height: 12),
              Text(
                'Syllabus: ${exam['syllabus']}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(
    Map<String, dynamic> result,
    ThemeData theme,
    int index,
  ) {
    final grade = result['grade'] as String;
    final percentage = result['percentage'] as double;
    Color gradeColor = _getGradeColor(grade);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradeColor.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: gradeColor.withOpacity(0.2), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: gradeColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.grade, color: gradeColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result['subject'] as String,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        result['examType'] as String,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      grade,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: gradeColor,
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: gradeColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Progress Bar
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: percentage / 100,
                child: Container(
                  decoration: BoxDecoration(
                    color: gradeColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Details
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Text(
                  result['examDate'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
                const Spacer(),
                Text(
                  'Max: ${result['maxMarks']} | Obtained: ${result['obtainedMarks']}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),

            if (result['remarks'] != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: gradeColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.comment, size: 16, color: gradeColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        result['remarks'] as String,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Helper Methods
  Map<String, int> _getScheduleStats() {
    return {'thisWeek': 2, 'nextWeek': 3, 'thisMonth': 7};
  }

  List<Map<String, dynamic>> _getUpcomingExams() {
    return [
      {
        'subject': 'Mathematics',
        'type': 'Mid-term Exam',
        'date': '2025-08-28',
        'time': '10:00 AM - 12:00 PM',
        'room': '101',
        'duration': '2 hours',
        'syllabus': 'Chapters 1-5: Algebra, Calculus, Trigonometry',
      },
      {
        'subject': 'Physics',
        'type': 'Unit Test',
        'date': '2025-08-30',
        'time': '2:00 PM - 3:30 PM',
        'room': '203',
        'duration': '1.5 hours',
        'syllabus': 'Mechanics, Thermodynamics',
      },
      {
        'subject': 'Chemistry',
        'type': 'Practical Exam',
        'date': '2025-09-02',
        'time': '9:00 AM - 12:00 PM',
        'room': 'Lab-A',
        'duration': '3 hours',
        'syllabus': 'Organic Chemistry Lab Work',
      },
      {
        'subject': 'English Literature',
        'type': 'Essay Exam',
        'date': '2025-09-05',
        'time': '11:00 AM - 1:00 PM',
        'room': '105',
        'duration': '2 hours',
        'syllabus': 'Shakespeare, Modern Poetry',
      },
    ];
  }

  List<Map<String, dynamic>> _getExamResults() {
    return [
      // Mid-term Exam Results - August 20, 2025
      {
        'subject': 'Computer Science',
        'examType': 'Mid-term Exam',
        'grade': 'A+',
        'percentage': 98.0,
        'obtainedMarks': 98,
        'maxMarks': 100,
        'examDate': '2025-08-20',
        'remarks': 'Excellent understanding of algorithms and data structures.',
      },
      {
        'subject': 'Mathematics',
        'examType': 'Mid-term Exam',
        'grade': 'A-',
        'percentage': 89.0,
        'obtainedMarks': 89,
        'maxMarks': 100,
        'examDate': '2025-08-20',
        'remarks': 'Strong problem-solving skills, minor calculation errors.',
      },
      {
        'subject': 'Physics',
        'examType': 'Mid-term Exam',
        'grade': 'A',
        'percentage': 92.0,
        'obtainedMarks': 92,
        'maxMarks': 100,
        'examDate': '2025-08-20',
        'remarks': 'Good understanding of thermodynamics principles.',
      },
      {
        'subject': 'Chemistry',
        'examType': 'Mid-term Exam',
        'grade': 'A',
        'percentage': 94.0,
        'obtainedMarks': 94,
        'maxMarks': 100,
        'examDate': '2025-08-20',
        'remarks': 'Excellent lab work and theoretical knowledge.',
      },
      {
        'subject': 'English Literature',
        'examType': 'Mid-term Exam',
        'grade': 'B+',
        'percentage': 87.0,
        'obtainedMarks': 87,
        'maxMarks': 100,
        'examDate': '2025-08-20',
        'remarks': 'Good analysis but could improve essay structure.',
      },

      // Unit Test Results - August 15, 2025
      {
        'subject': 'Biology',
        'examType': 'Unit Test',
        'grade': 'A+',
        'percentage': 96.0,
        'obtainedMarks': 96,
        'maxMarks': 100,
        'examDate': '2025-08-15',
        'remarks': 'Outstanding performance in cell biology and genetics.',
      },
      {
        'subject': 'History',
        'examType': 'Unit Test',
        'grade': 'A',
        'percentage': 91.0,
        'obtainedMarks': 91,
        'maxMarks': 100,
        'examDate': '2025-08-15',
        'remarks': 'Excellent knowledge of World War II events and timeline.',
      },
      {
        'subject': 'Geography',
        'examType': 'Unit Test',
        'grade': 'B+',
        'percentage': 85.0,
        'obtainedMarks': 85,
        'maxMarks': 100,
        'examDate': '2025-08-15',
        'remarks': 'Good understanding of climate patterns and ecosystems.',
      },

      // Quiz Results - August 12, 2025
      {
        'subject': 'Computer Science',
        'examType': 'Quiz',
        'grade': 'A+',
        'percentage': 100.0,
        'obtainedMarks': 100,
        'maxMarks': 100,
        'examDate': '2025-08-12',
        'remarks': 'Perfect score in programming fundamentals quiz.',
      },
      {
        'subject': 'Mathematics',
        'examType': 'Quiz',
        'grade': 'A',
        'percentage': 93.0,
        'obtainedMarks': 93,
        'maxMarks': 100,
        'examDate': '2025-08-12',
        'remarks': 'Excellent performance in calculus problems.',
      },
      {
        'subject': 'Physics',
        'examType': 'Quiz',
        'grade': 'B+',
        'percentage': 88.0,
        'obtainedMarks': 88,
        'maxMarks': 100,
        'examDate': '2025-08-12',
        'remarks': 'Good understanding of motion and force concepts.',
      },

      // Lab Report Results - August 08, 2025
      {
        'subject': 'Chemistry',
        'examType': 'Lab Report',
        'grade': 'A+',
        'percentage': 97.0,
        'obtainedMarks': 97,
        'maxMarks': 100,
        'examDate': '2025-08-08',
        'remarks': 'Outstanding experimental procedure and analysis.',
      },
      {
        'subject': 'Physics',
        'examType': 'Lab Report',
        'grade': 'A',
        'percentage': 94.0,
        'obtainedMarks': 94,
        'maxMarks': 100,
        'examDate': '2025-08-08',
        'remarks': 'Detailed analysis of pendulum motion experiment.',
      },
      {
        'subject': 'Biology',
        'examType': 'Lab Report',
        'grade': 'A-',
        'percentage': 90.0,
        'obtainedMarks': 90,
        'maxMarks': 100,
        'examDate': '2025-08-08',
        'remarks': 'Good microscopy work and cell observation.',
      },

      // Final Exam Results - July 25, 2025
      {
        'subject': 'Computer Science',
        'examType': 'Final Exam',
        'grade': 'A+',
        'percentage': 99.0,
        'obtainedMarks': 99,
        'maxMarks': 100,
        'examDate': '2025-07-25',
        'remarks': 'Exceptional performance across all CS topics.',
      },
      {
        'subject': 'Mathematics',
        'examType': 'Final Exam',
        'grade': 'A',
        'percentage': 92.0,
        'obtainedMarks': 92,
        'maxMarks': 100,
        'examDate': '2025-07-25',
        'remarks': 'Strong performance in advanced mathematics.',
      },
      {
        'subject': 'Physics',
        'examType': 'Final Exam',
        'grade': 'A',
        'percentage': 93.0,
        'obtainedMarks': 93,
        'maxMarks': 100,
        'examDate': '2025-07-25',
        'remarks': 'Excellent understanding of quantum mechanics.',
      },
      {
        'subject': 'Chemistry',
        'examType': 'Final Exam',
        'grade': 'A-',
        'percentage': 89.0,
        'obtainedMarks': 89,
        'maxMarks': 100,
        'examDate': '2025-07-25',
        'remarks': 'Good performance in organic chemistry section.',
      },
      {
        'subject': 'English Literature',
        'examType': 'Final Exam',
        'grade': 'B+',
        'percentage': 86.0,
        'obtainedMarks': 86,
        'maxMarks': 100,
        'examDate': '2025-07-25',
        'remarks': 'Good literary analysis and critical thinking.',
      },
      {
        'subject': 'History',
        'examType': 'Final Exam',
        'grade': 'A',
        'percentage': 91.0,
        'obtainedMarks': 91,
        'maxMarks': 100,
        'examDate': '2025-07-25',
        'remarks': 'Excellent knowledge of historical events and contexts.',
      },
    ];
  }

  bool _isExamUrgent(String examDate) {
    final exam = DateTime.parse(examDate);
    final now = DateTime.now();
    final difference = exam.difference(now).inDays;
    return difference <= 3; // Urgent if within 3 days
  }

  int _getDaysUntilExam(String examDate) {
    final exam = DateTime.parse(examDate);
    final now = DateTime.now();
    return exam.difference(now).inDays;
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A+':
      case 'A':
        return AppColors.success;
      case 'A-':
      case 'B+':
      case 'B':
        return AppColors.info;
      case 'B-':
      case 'C+':
      case 'C':
        return AppColors.warning;
      default:
        return AppColors.error;
    }
  }

  void _showCalendarView(BuildContext context) {
    final examDates = _getExamDates();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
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
                      AppColors.info,
                      AppColors.info.withOpacity(0.8),
                      AppColors.primary.withOpacity(0.6),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.calendar_view_month,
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
                            'Exam Calendar',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            'View upcoming exams by date',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withOpacity(0.8),
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),

              // Calendar
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Calendar Widget
                      TableCalendar<Map<String, dynamic>>(
                        firstDay: DateTime.utc(2024, 1, 1),
                        lastDay: DateTime.utc(2026, 12, 31),
                        focusedDay: _focusedDay,
                        eventLoader: (day) {
                          return examDates[day] ?? [];
                        },
                        startingDayOfWeek: StartingDayOfWeek.monday,
                        calendarStyle: CalendarStyle(
                          outsideDaysVisible: false,
                          markerDecoration: BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          todayDecoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.7),
                            shape: BoxShape.circle,
                          ),
                          selectedDecoration: BoxDecoration(
                            color: AppColors.info,
                            shape: BoxShape.circle,
                          ),
                          weekendTextStyle: TextStyle(
                            color: AppColors.error.withOpacity(0.7),
                          ),
                        ),
                        headerStyle: HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          decoration: BoxDecoration(
                            color: AppColors.info.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          titleTextStyle: TextStyle(
                            color: AppColors.info,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          leftChevronIcon: Icon(
                            Icons.chevron_left,
                            color: AppColors.info,
                          ),
                          rightChevronIcon: Icon(
                            Icons.chevron_right,
                            color: AppColors.info,
                          ),
                        ),
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;
                            _focusedDay = focusedDay;
                          });
                        },
                        selectedDayPredicate: (day) {
                          return isSameDay(_selectedDay, day);
                        },
                      ),

                      const SizedBox(height: 16),

                      // Exam details for selected day
                      if (_selectedDay != null &&
                          examDates[_selectedDay] != null)
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.info.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.info.withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.event,
                                      color: AppColors.info,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Exams on ${_selectedDay!.day}/${_selectedDay!.month}/${_selectedDay!.year}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.info,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: examDates[_selectedDay]!.length,
                                    itemBuilder: (context, index) {
                                      final exam =
                                          examDates[_selectedDay]![index];
                                      return Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: AppColors.info.withOpacity(
                                              0.2,
                                            ),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              exam['subject'] as String,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${exam['type']} • ${exam['time']} • Room ${exam['room']}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: Colors.grey.shade600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (_selectedDay != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_available,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No exams on this date',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<DateTime, List<Map<String, dynamic>>> _getExamDates() {
    final exams = _getUpcomingExams();
    final examDates = <DateTime, List<Map<String, dynamic>>>{};

    for (final exam in exams) {
      final examDate = DateTime.parse(exam['date'] as String);
      final dateOnly = DateTime(examDate.year, examDate.month, examDate.day);

      if (examDates[dateOnly] == null) {
        examDates[dateOnly] = [];
      }
      examDates[dateOnly]!.add(exam);
    }

    return examDates;
  }

  void _showGradeAnalysis(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.analytics, color: AppColors.info),
            const SizedBox(width: 12),
            const Text('Grade Analysis'),
          ],
        ),
        content: const Text(
          'Detailed grade analysis and performance insights are under development!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: AppColors.info),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Enhanced Methods for Exam-wise Results Organization
  Map<String, Map<String, dynamic>> _groupResultsByExamType(
    List<Map<String, dynamic>> results,
  ) {
    final Map<String, Map<String, dynamic>> groupedResults = {};

    for (final result in results) {
      final examType = result['examType'] as String;
      final examDate = result['examDate'] as String;

      if (groupedResults[examType] == null) {
        groupedResults[examType] = {
          'examDate': examDate,
          'subjects': <Map<String, dynamic>>[],
        };
      }
      groupedResults[examType]!['subjects'].add(result);
    }

    // Sort exam types by date (most recent first)
    final sortedEntries = groupedResults.entries.toList()
      ..sort((a, b) {
        final dateA = DateTime.parse(a.value['examDate'] as String);
        final dateB = DateTime.parse(b.value['examDate'] as String);
        return dateB.compareTo(dateA);
      });

    return Map.fromEntries(sortedEntries);
  }

  Widget _buildExamResultCard(
    String examType,
    Map<String, dynamic> examData,
    ThemeData theme,
  ) {
    final subjects = examData['subjects'] as List<Map<String, dynamic>>;
    final examDate = DateTime.parse(examData['examDate'] as String);
    final formattedDate = '${examDate.day}/${examDate.month}/${examDate.year}';

    // Calculate overall performance for this exam
    final totalPercentage = subjects.fold(
      0.0,
      (sum, subject) => sum + (subject['percentage'] as double),
    );
    final averagePercentage = totalPercentage / subjects.length;
    final examColor = _getExamTypeColor(examType);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: examColor.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        childrenPadding: const EdgeInsets.all(20),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: examColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_getExamTypeIcon(examType), color: examColor, size: 24),
        ),
        title: Text(
          examType,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 6),
                Text(
                  formattedDate,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.assignment, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 6),
                Text(
                  '${subjects.length} subjects',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Average: ${averagePercentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: examColor,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: averagePercentage / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: examColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        children: [
          // Subject Results for this Exam
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Subject Results',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: examColor,
                  ),
                ),
              ),

              ...subjects
                  .map((subject) => _buildSubjectResultTile(subject, theme))
                  .toList(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectResultTile(
    Map<String, dynamic> subject,
    ThemeData theme,
  ) {
    final grade = subject['grade'] as String;
    final percentage = subject['percentage'] as double;
    final gradeColor = _getGradeColor(grade);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gradeColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gradeColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          // Subject Info
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject['subject'] as String,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subject['remarks'] as String? ?? 'No remarks',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Grade and Score
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: gradeColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  grade,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${subject['obtainedMarks']}/${subject['maxMarks']}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: gradeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getExamTypeColor(String examType) {
    switch (examType.toLowerCase()) {
      case 'final exam':
      case 'final test':
        return AppColors.error;
      case 'mid-term exam':
      case 'midterm exam':
        return AppColors.primary;
      case 'unit test':
        return AppColors.info;
      case 'quiz':
        return AppColors.warning;
      case 'lab report':
      case 'practical exam':
        return AppColors.success;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getExamTypeIcon(String examType) {
    switch (examType.toLowerCase()) {
      case 'final exam':
      case 'final test':
        return Icons.school;
      case 'mid-term exam':
      case 'midterm exam':
        return Icons.assignment_turned_in;
      case 'unit test':
        return Icons.quiz;
      case 'quiz':
        return Icons.help_outline;
      case 'lab report':
      case 'practical exam':
        return Icons.science;
      default:
        return Icons.assignment;
    }
  }

  // Enhanced Methods for Date-wise Results and Calendar
  Map<String, List<Map<String, dynamic>>> _groupResultsByDate(
    List<Map<String, dynamic>> results,
  ) {
    final Map<String, List<Map<String, dynamic>>> groupedResults = {};

    for (final result in results) {
      final dateKey = result['examDate'] as String;
      if (groupedResults[dateKey] == null) {
        groupedResults[dateKey] = [];
      }
      groupedResults[dateKey]!.add(result);
    }

    // Sort by date (most recent first)
    final sortedEntries = groupedResults.entries.toList()
      ..sort((a, b) {
        final dateA = DateTime.parse(a.key);
        final dateB = DateTime.parse(b.key);
        return dateB.compareTo(dateA);
      });

    return Map.fromEntries(sortedEntries);
  }

  Widget _buildDateWiseResultGroup(
    String dateKey,
    List<Map<String, dynamic>> results,
    ThemeData theme,
  ) {
    final date = DateTime.parse(dateKey);
    final formattedDate = '${date.day}/${date.month}/${date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.info.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.info.withOpacity(0.1),
                  AppColors.primary.withOpacity(0.05),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.calendar_today,
                    color: AppColors.info,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formattedDate,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.info,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${results.length} result${results.length > 1 ? 's' : ''}',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Results for this date
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: results
                  .map(
                    (result) => _buildCompactResultCard(
                      result,
                      theme,
                      results.indexOf(result),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactResultCard(
    Map<String, dynamic> result,
    ThemeData theme,
    int index,
  ) {
    final grade = result['grade'] as String;
    final percentage = result['percentage'] as double;
    Color gradeColor = _getGradeColor(grade);

    return Container(
      margin: EdgeInsets.only(bottom: index < 2 ? 12 : 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gradeColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gradeColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          // Subject and Grade
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result['subject'] as String,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  result['examType'] as String,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          // Grade and Percentage
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  grade,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: gradeColor,
                  ),
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: gradeColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Progress Indicator
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: percentage / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: gradeColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${result['obtainedMarks']}/${result['maxMarks']}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailedGradeAnalysis(BuildContext context) {
    final results = _getExamResults();
    final subjectAnalysis = _calculateSubjectAnalysis(results);
    final overallStats = _calculateOverallStats(results);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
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
                      AppColors.success,
                      AppColors.success.withOpacity(0.8),
                      AppColors.info.withOpacity(0.6),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.analytics,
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
                            'Grade Analysis',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            'Detailed Performance Insights',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withOpacity(0.8),
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),

              // Analysis Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Overall Statistics
                      _buildOverallStatsSection(overallStats, context),

                      const SizedBox(height: 24),

                      // Subject-wise Analysis
                      _buildSubjectAnalysisSection(subjectAnalysis, context),

                      const SizedBox(height: 24),

                      // Performance Trends
                      _buildPerformanceTrendsSection(results, context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _calculateSubjectAnalysis(
    List<Map<String, dynamic>> results,
  ) {
    Map<String, List<double>> subjectScores = {};

    for (final result in results) {
      final subject = result['subject'] as String;
      final percentage = result['percentage'] as double;

      if (subjectScores[subject] == null) {
        subjectScores[subject] = [];
      }
      subjectScores[subject]!.add(percentage);
    }

    Map<String, Map<String, dynamic>> analysis = {};

    for (final entry in subjectScores.entries) {
      final scores = entry.value;
      final average = scores.reduce((a, b) => a + b) / scores.length;
      final highest = scores.reduce((a, b) => a > b ? a : b);
      final lowest = scores.reduce((a, b) => a < b ? a : b);

      analysis[entry.key] = {
        'average': average,
        'highest': highest,
        'lowest': lowest,
        'improvement': scores.length > 1 ? scores.last - scores.first : 0.0,
        'totalExams': scores.length,
      };
    }

    return analysis;
  }

  Map<String, dynamic> _calculateOverallStats(
    List<Map<String, dynamic>> results,
  ) {
    if (results.isEmpty) return {};

    final percentages = results.map((r) => r['percentage'] as double).toList();
    final average = percentages.reduce((a, b) => a + b) / percentages.length;
    final highest = percentages.reduce((a, b) => a > b ? a : b);
    final lowest = percentages.reduce((a, b) => a < b ? a : b);

    final gradeDistribution = <String, int>{};
    for (final result in results) {
      final grade = result['grade'] as String;
      gradeDistribution[grade] = (gradeDistribution[grade] ?? 0) + 1;
    }

    return {
      'average': average,
      'highest': highest,
      'lowest': lowest,
      'totalExams': results.length,
      'gradeDistribution': gradeDistribution,
    };
  }

  Widget _buildOverallStatsSection(
    Map<String, dynamic> stats,
    BuildContext context,
  ) {
    if (stats.isEmpty) return Container();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overall Performance',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.success,
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Average',
                '${(stats['average'] as double).toStringAsFixed(1)}%',
                Icons.trending_up,
                AppColors.success,
                Theme.of(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Best Score',
                '${(stats['highest'] as double).toStringAsFixed(1)}%',
                Icons.star,
                AppColors.info,
                Theme.of(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Total Exams',
                '${stats['totalExams']}',
                Icons.quiz,
                AppColors.primary,
                Theme.of(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubjectAnalysisSection(
    Map<String, dynamic> analysis,
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subject-wise Performance',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.info,
          ),
        ),
        const SizedBox(height: 16),

        ...analysis.entries.map((entry) {
          final subject = entry.key;
          final data = entry.value as Map<String, dynamic>;
          final average = data['average'] as double;
          final improvement = data['improvement'] as double;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.info.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${data['totalExams']} exam${data['totalExams'] > 1 ? 's' : ''}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      Text(
                        '${average.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.info,
                        ),
                      ),
                      Text(
                        'Average',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            improvement >= 0
                                ? Icons.trending_up
                                : Icons.trending_down,
                            color: improvement >= 0
                                ? AppColors.success
                                : AppColors.error,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${improvement.abs().toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: improvement >= 0
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Trend',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildPerformanceTrendsSection(
    List<Map<String, dynamic>> results,
    BuildContext context,
  ) {
    // Sort results by date
    final sortedResults = List<Map<String, dynamic>>.from(results);
    sortedResults.sort(
      (a, b) => DateTime.parse(
        a['examDate'],
      ).compareTo(DateTime.parse(b['examDate'])),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Trends',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                'Recent Performance Timeline',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              ...sortedResults.take(5).map((result) {
                final date = DateTime.parse(result['examDate']);
                final grade = result['grade'] as String;
                final percentage = result['percentage'] as double;
                final color = _getGradeColor(grade);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              result['subject'] as String,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${date.day}/${date.month}/${date.year}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '$grade (${percentage.toStringAsFixed(1)}%)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }
}
