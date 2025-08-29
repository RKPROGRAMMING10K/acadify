import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/exam_models.dart';
import '../../providers/exam_providers.dart';
import '../../widgets/exam_components.dart';
import 'widgets/bulk_grading_dialog.dart';

class GradePostingScreen extends ConsumerStatefulWidget {
  final Exam exam;

  const GradePostingScreen({super.key, required this.exam});

  @override
  ConsumerState<GradePostingScreen> createState() => _GradePostingScreenState();
}

class _GradePostingScreenState extends ConsumerState<GradePostingScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late TabController _tabController;

  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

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
    _searchController.dispose();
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
            _buildExamInfoCard(theme),
            _buildTabBar(theme),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildGradingTab(), _buildStatisticsTab()],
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
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Grade Posting',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            widget.exam.title,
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
          child: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              switch (value) {
                case 'export':
                  _exportGrades();
                  break;
                case 'bulk_grade':
                  _showBulkGradingDialog();
                  break;
                case 'send_notifications':
                  _sendGradeNotifications();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Export Grades'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'bulk_grade',
                child: Row(
                  children: [
                    Icon(Icons.batch_prediction),
                    SizedBox(width: 8),
                    Text('Bulk Grading'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'send_notifications',
                child: Row(
                  children: [
                    Icon(Icons.notifications_active),
                    SizedBox(width: 8),
                    Text('Send Notifications'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExamInfoCard(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(16),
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
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.grade, color: AppColors.success, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.exam.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '${widget.exam.subject} • ${widget.exam.examType}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildInfoTile(
                  'Date',
                  _formatDate(widget.exam.examDate),
                  Icons.calendar_today,
                ),
              ),
              Expanded(
                child: _buildInfoTile(
                  'Max Marks',
                  '${widget.exam.maxMarks}',
                  Icons.grade,
                ),
              ),
              Expanded(
                child: _buildInfoTile(
                  'Students',
                  '${widget.exam.enrolledStudents.length}',
                  Icons.group,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: AppColors.success, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.success,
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

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withOpacity(0.1),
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
        borderRadius: BorderRadius.circular(25),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.grey.shade50, Colors.white],
              stops: const [0.0, 0.5, 1.0],
            ),
            border: Border.all(
              color: AppColors.success.withOpacity(0.1),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.success,
                  AppColors.success.withOpacity(0.9),
                  AppColors.info.withOpacity(0.8),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: AppColors.info.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.all(4),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey.shade600,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.grade, size: 18),
                    const SizedBox(width: 8),
                    const Text('Grading'),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.analytics, size: 18),
                    const SizedBox(width: 8),
                    const Text('Statistics'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGradingTab() {
    final students = ref.watch(studentsProvider);
    final examResults = ref.watch(examResultsProvider);

    final enrolledStudents = students
        .where((student) => widget.exam.enrolledStudents.contains(student.id))
        .toList();

    final filteredStudents = enrolledStudents.where((student) {
      return student.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          student.rollNumber.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Column(
      children: [
        // Search Bar
        Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search students...',
              prefixIcon: Icon(Icons.search, color: AppColors.success),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),

        // Grading Progress
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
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
            borderRadius: BorderRadius.circular(12),
          ),
          child: _buildGradingProgress(enrolledStudents, examResults),
        ),

        const SizedBox(height: 16),

        // Student List
        Expanded(
          child: filteredStudents.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = filteredStudents[index];
                    final result = examResults.firstWhere(
                      (r) =>
                          r.examId == widget.exam.id &&
                          r.studentId == student.id,
                      orElse: () => ExamResult(
                        id: '',
                        examId: widget.exam.id,
                        studentId: student.id,
                        studentName: student.name,
                        studentRollNumber: student.rollNumber,
                        obtainedMarks: 0,
                        maxMarks: widget.exam.maxMarks.toDouble(),
                        percentage: 0,
                        grade: '',
                        gradedAt: DateTime.now(),
                        teacherId: 'current_teacher',
                      ),
                    );

                    return StudentGradeCard(
                      student: student,
                      result: result.grade.isEmpty ? null : result,
                      onGrade: () => _showGradingDialog(student, result),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildGradingProgress(
    List<Student> students,
    List<ExamResult> results,
  ) {
    final gradedCount = students.where((student) {
      final result = results.firstWhere(
        (r) => r.examId == widget.exam.id && r.studentId == student.id,
        orElse: () => ExamResult(
          id: '',
          examId: widget.exam.id,
          studentId: student.id,
          studentName: student.name,
          studentRollNumber: student.rollNumber,
          obtainedMarks: 0,
          maxMarks: widget.exam.maxMarks.toDouble(),
          percentage: 0,
          grade: '',
          gradedAt: DateTime.now(),
          teacherId: 'current_teacher',
        ),
      );
      return result.grade.isNotEmpty;
    }).length;

    final progress = students.isNotEmpty ? gradedCount / students.length : 0.0;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.info.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.assignment_turned_in,
            color: AppColors.info,
            size: 20,
          ),
        ),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Grading Progress',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$gradedCount/${students.length} (${(progress * 100).toStringAsFixed(0)}%)',
                    style: TextStyle(
                      color: AppColors.info,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.info),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsTab() {
    return Consumer(
      builder: (context, ref, child) {
        final statisticsAsync = ref.watch(
          examStatisticsProvider(widget.exam.id),
        );

        return statisticsAsync.when(
          data: (statistics) => _buildStatisticsContent(statistics),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) =>
              Center(child: Text('Error loading statistics: $error')),
        );
      },
    );
  }

  Widget _buildStatisticsContent(ExamStatistics statistics) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview Stats
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Average Score',
                  '${statistics.averageMarks.toStringAsFixed(1)}',
                  Icons.trending_up,
                  AppColors.info,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Highest Score',
                  '${statistics.highestMarks.toStringAsFixed(0)}',
                  Icons.star,
                  AppColors.success,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Pass Rate',
                  '${statistics.passPercentage.toStringAsFixed(0)}%',
                  Icons.check_circle,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Attendance',
                  '${statistics.presentStudents}/${statistics.totalStudents}',
                  Icons.people,
                  AppColors.warning,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Grade Distribution
          Text(
            'Grade Distribution',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: statistics.gradeDistribution.entries.map((entry) {
                final grade = entry.key;
                final count = entry.value;
                final percentage = statistics.presentStudents > 0
                    ? (count / statistics.presentStudents) * 100
                    : 0.0;
                final color = _getGradeColor(grade);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            grade,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Grade $grade',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '$count students (${percentage.toStringAsFixed(0)}%)',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 4),

                            LinearProgressIndicator(
                              value: percentage / 100,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 24),

          // Performance Insights
          _buildPerformanceInsights(statistics, theme),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);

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
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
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

  Widget _buildPerformanceInsights(ExamStatistics statistics, ThemeData theme) {
    final insights = <Map<String, dynamic>>[];

    // Generate insights based on statistics
    if (statistics.averageMarks >= 85) {
      insights.add({
        'type': 'excellent',
        'icon': Icons.emoji_events,
        'color': AppColors.success,
        'title': 'Excellent Performance',
        'description':
            'Class performed exceptionally well with an average of ${statistics.averageMarks.toStringAsFixed(1)}%',
      });
    } else if (statistics.averageMarks >= 70) {
      insights.add({
        'type': 'good',
        'icon': Icons.thumb_up,
        'color': AppColors.info,
        'title': 'Good Performance',
        'description':
            'Class showed good understanding with an average of ${statistics.averageMarks.toStringAsFixed(1)}%',
      });
    } else {
      insights.add({
        'type': 'needs_improvement',
        'icon': Icons.trending_up,
        'color': AppColors.warning,
        'title': 'Needs Improvement',
        'description':
            'Consider additional support with average of ${statistics.averageMarks.toStringAsFixed(1)}%',
      });
    }

    if (statistics.passPercentage >= 90) {
      insights.add({
        'type': 'high_pass_rate',
        'icon': Icons.check_circle,
        'color': AppColors.success,
        'title': 'High Pass Rate',
        'description':
            '${statistics.passPercentage.toStringAsFixed(0)}% of students passed the exam',
      });
    }

    if (statistics.absentStudents > 0) {
      insights.add({
        'type': 'attendance_concern',
        'icon': Icons.warning,
        'color': AppColors.error,
        'title': 'Attendance Concern',
        'description':
            '${statistics.absentStudents} students were absent from the exam',
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Insights',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        ...insights.map((insight) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (insight['color'] as Color).withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (insight['color'] as Color).withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (insight['color'] as Color).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    insight['icon'] as IconData,
                    color: insight['color'] as Color,
                    size: 20,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        insight['title'] as String,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: insight['color'] as Color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        insight['description'] as String,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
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

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No students found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search query',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  void _showGradingDialog(Student student, ExamResult existingResult) {
    showDialog(
      context: context,
      builder: (context) => GradingDialog(
        student: student,
        exam: widget.exam,
        existingResult: existingResult.grade.isEmpty ? null : existingResult,
        onSave: (result) {
          if (existingResult.grade.isEmpty) {
            ref.read(examResultsProvider.notifier).addResult(result);
          } else {
            ref.read(examResultsProvider.notifier).updateResult(result);
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Grade saved for ${student.name}'),
              backgroundColor: AppColors.success,
            ),
          );
        },
      ),
    );
  }

  void _showBulkGradingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BulkGradingDialog(exam: widget.exam),
    );
  }

  void _exportGrades() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Grades exported successfully!'),
        backgroundColor: AppColors.success,
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () {
            // In real app, open the exported file
          },
        ),
      ),
    );
  }

  void _sendGradeNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.notifications_active, color: AppColors.success),
            const SizedBox(width: 12),
            const Text('Send Notifications'),
          ],
        ),
        content: const Text(
          'This will send grade notifications to all students who have been graded. Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Grade notifications sent to students!'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            child: const Text('Send'),
          ),
        ],
      ),
    );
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
