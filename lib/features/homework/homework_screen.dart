import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../core/theme.dart';

class HomeworkScreen extends StatefulWidget {
  const HomeworkScreen({super.key});

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  String _selectedFilter = 'All';
  String _selectedSubject = 'All Subjects';
  String _selectedStatus = 'All Status';
  List<Map<String, dynamic>> _filteredHomework = [];

  final List<String> _filterOptions = [
    'All',
    'Due Today',
    'Upcoming',
    'Overdue',
    'Completed',
  ];
  final List<String> _subjectOptions = [
    'All Subjects',
    'Mathematics',
    'Physics',
    'Chemistry',
    'English Literature',
    'History',
    'Computer Science',
    'Biology',
  ];
  final List<String> _statusOptions = [
    'All Status',
    'Pending',
    'Submitted',
    'Reviewed',
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _filteredHomework = _getAllHomework();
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
        child: Column(
          children: [
            // Filter Section
            _buildFilterSection(theme),

            // Stats Row
            _buildStatsRow(theme),

            // Homework List
            Expanded(child: _buildHomeworkList(theme)),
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
              AppColors.warning,
              AppColors.warning.withOpacity(0.8),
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
            'Homework',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${_filteredHomework.length} assignments',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => _showSearchDialog(context),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 16, left: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onPressed: () => _showAdvancedFilterDialog(context),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _filterOptions.map((filter) {
            final isSelected = _selectedFilter == filter;
            return Container(
              margin: const EdgeInsets.only(right: 12),
              child: FilterChip(
                label: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = filter;
                    _applyFilters();
                  });
                },
                backgroundColor: Colors.transparent,
                selectedColor: AppColors.warning,
                side: BorderSide(
                  color: AppColors.warning.withOpacity(0.5),
                  width: 1.5,
                ),
                elevation: isSelected ? 4 : 0,
                shadowColor: AppColors.warning.withOpacity(0.3),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatsRow(ThemeData theme) {
    final stats = _getHomeworkStats();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Pending',
              '${stats['pending']}',
              Icons.pending_actions,
              AppColors.warning,
              theme,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Submitted',
              '${stats['submitted']}',
              Icons.check_circle,
              AppColors.success,
              theme,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Overdue',
              '${stats['overdue']}',
              Icons.warning,
              AppColors.error,
              theme,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Reviewed',
              '${stats['reviewed']}',
              Icons.rate_review,
              AppColors.info,
              theme,
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.all(12),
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(
            count,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHomeworkList(ThemeData theme) {
    if (_filteredHomework.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No homework found',
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your filters',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredHomework.length,
      itemBuilder: (context, index) {
        final homework = _filteredHomework[index];
        return _buildHomeworkCard(homework, theme, index);
      },
    );
  }

  Widget _buildHomeworkCard(
    Map<String, dynamic> homework,
    ThemeData theme,
    int index,
  ) {
    final status = homework['status'] as String;
    final isOverdue = _isOverdue(homework['dueDate'] as String);

    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'Submitted':
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle;
        break;
      case 'Reviewed':
        statusColor = AppColors.info;
        statusIcon = Icons.rate_review;
        break;
      default:
        statusColor = isOverdue ? AppColors.error : AppColors.warning;
        statusIcon = isOverdue ? Icons.warning : Icons.pending_actions;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 50)),
      curve: Curves.easeOutBack,
      builder: (context, animation, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - animation)),
          child: Opacity(
            opacity: animation.clamp(0.0, 1.0), // Clamp opacity to valid range
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
                border: Border.all(
                  color: statusColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: InkWell(
                onTap: () => _showHomeworkDetails(context, homework),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              statusIcon,
                              color: statusColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  homework['title'] as String,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  homework['subject'] as String,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: statusColor,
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
                              color: statusColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Description
                      Text(
                        homework['description'] as String,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 12),

                      // Footer Row
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 16,
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Due: ${homework['dueDate']}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isOverdue
                                  ? AppColors.error
                                  : theme.colorScheme.onSurface.withOpacity(
                                      0.6,
                                    ),
                              fontWeight: isOverdue
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                          const Spacer(),
                          if (homework['priority'] == 'High') ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'High Priority',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                            color: theme.colorScheme.onSurface.withOpacity(0.3),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Helper Methods
  void _applyFilters() {
    List<Map<String, dynamic>> homework = _getAllHomework();

    // Apply main filter
    switch (_selectedFilter) {
      case 'Due Today':
        homework = homework
            .where((h) => _isDueToday(h['dueDate'] as String))
            .toList();
        break;
      case 'Upcoming':
        homework = homework
            .where((h) => _isUpcoming(h['dueDate'] as String))
            .toList();
        break;
      case 'Overdue':
        homework = homework
            .where((h) => _isOverdue(h['dueDate'] as String))
            .toList();
        break;
      case 'Completed':
        homework = homework
            .where(
              (h) => h['status'] == 'Submitted' || h['status'] == 'Reviewed',
            )
            .toList();
        break;
    }

    // Apply subject filter
    if (_selectedSubject != 'All Subjects') {
      homework = homework
          .where((h) => h['subject'] == _selectedSubject)
          .toList();
    }

    // Apply status filter
    if (_selectedStatus != 'All Status') {
      homework = homework.where((h) => h['status'] == _selectedStatus).toList();
    }

    setState(() {
      _filteredHomework = homework;
    });
  }

  bool _isDueToday(String dueDateStr) {
    final dueDate = DateTime.parse(dueDateStr);
    final today = DateTime.now();
    return dueDate.year == today.year &&
        dueDate.month == today.month &&
        dueDate.day == today.day;
  }

  bool _isUpcoming(String dueDateStr) {
    final dueDate = DateTime.parse(dueDateStr);
    final today = DateTime.now();
    return dueDate.isAfter(today) && !_isDueToday(dueDateStr);
  }

  bool _isOverdue(String dueDateStr) {
    final dueDate = DateTime.parse(dueDateStr);
    final today = DateTime.now();
    return dueDate.isBefore(today) && !_isDueToday(dueDateStr);
  }

  Map<String, int> _getHomeworkStats() {
    final all = _getAllHomework();
    return {
      'pending': all.where((h) => h['status'] == 'Pending').length,
      'submitted': all.where((h) => h['status'] == 'Submitted').length,
      'overdue': all
          .where(
            (h) =>
                _isOverdue(h['dueDate'] as String) && h['status'] == 'Pending',
          )
          .length,
      'reviewed': all.where((h) => h['status'] == 'Reviewed').length,
    };
  }

  List<Map<String, dynamic>> _getAllHomework() {
    // Sample homework data - in a real app, this would come from an API
    return [
      {
        'id': '1',
        'title': 'Algebra Problem Set Chapter 5',
        'subject': 'Mathematics',
        'description':
            'Complete exercises 1-20 from chapter 5. Show all working steps clearly.',
        'dueDate': '2025-08-26',
        'assignedDate': '2025-08-20',
        'status': 'Pending',
        'priority': 'High',
        'teacher': 'Dr. Smith',
      },
      {
        'id': '2',
        'title': 'Physics Lab Report - Pendulum',
        'subject': 'Physics',
        'description':
            'Write a detailed lab report on pendulum motion experiment conducted last week.',
        'dueDate': '2025-08-28',
        'assignedDate': '2025-08-21',
        'status': 'Submitted',
        'priority': 'Medium',
        'teacher': 'Prof. Johnson',
      },
      {
        'id': '3',
        'title': 'Chemical Reactions Essay',
        'subject': 'Chemistry',
        'description':
            'Write a 500-word essay on different types of chemical reactions with examples.',
        'dueDate': '2025-08-24',
        'assignedDate': '2025-08-18',
        'status': 'Pending',
        'priority': 'High',
        'teacher': 'Dr. Wilson',
      },
      {
        'id': '4',
        'title': 'Shakespeare Analysis',
        'subject': 'English Literature',
        'description':
            'Analyze the themes in Act 1 of Romeo and Juliet. Minimum 300 words.',
        'dueDate': '2025-08-30',
        'assignedDate': '2025-08-22',
        'status': 'Pending',
        'priority': 'Medium',
        'teacher': 'Ms. Davis',
      },
      {
        'id': '5',
        'title': 'World War II Timeline',
        'subject': 'History',
        'description':
            'Create a detailed timeline of major events during World War II.',
        'dueDate': '2025-08-27',
        'assignedDate': '2025-08-19',
        'status': 'Reviewed',
        'priority': 'Medium',
        'teacher': 'Prof. Brown',
        'grade': 'A-',
        'feedback': 'Excellent work on the timeline. Good attention to detail.',
      },
      {
        'id': '6',
        'title': 'Programming Assignment - Sorting',
        'subject': 'Computer Science',
        'description':
            'Implement bubble sort and quick sort algorithms in Python. Compare their performance.',
        'dueDate': '2025-08-29',
        'assignedDate': '2025-08-23',
        'status': 'Pending',
        'priority': 'High',
        'teacher': 'Dr. Anderson',
      },
      {
        'id': '7',
        'title': 'Cell Division Diagram',
        'subject': 'Biology',
        'description':
            'Draw and label the stages of mitosis and meiosis with detailed explanations.',
        'dueDate': '2025-08-25',
        'assignedDate': '2025-08-20',
        'status': 'Submitted',
        'priority': 'Medium',
        'teacher': 'Prof. Taylor',
      },
    ];
  }

  void _showHomeworkDetails(
    BuildContext context,
    Map<String, dynamic> homework,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Text(
                  homework['title'] as String,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Subject
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    homework['subject'] as String,
                    style: TextStyle(
                      color: AppColors.info,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Description
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  homework['description'] as String,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),

                // Details
                _buildDetailRow('Teacher', homework['teacher'] as String),
                _buildDetailRow('Due Date', homework['dueDate'] as String),
                _buildDetailRow('Status', homework['status'] as String),
                if (homework['grade'] != null)
                  _buildDetailRow('Grade', homework['grade'] as String),
                if (homework['feedback'] != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Feedback',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    homework['feedback'] as String,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],

                const Spacer(),

                // Action Button
                if (homework['status'] == 'Pending')
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _showSubmitDialog(context, homework);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Submit Homework',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _showAdvancedFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Advanced Filters'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedSubject,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: _subjectOptions.map((subject) {
                return DropdownMenuItem(value: subject, child: Text(subject));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSubject = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Status'),
              items: _statusOptions.map((status) {
                return DropdownMenuItem(value: status, child: Text(status));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedSubject = 'All Subjects';
                _selectedStatus = 'All Status';
                _selectedFilter = 'All';
                _applyFilters();
              });
              Navigator.of(context).pop();
            },
            child: const Text('Reset'),
          ),
          TextButton(
            onPressed: () {
              _applyFilters();
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.search, color: AppColors.info),
            const SizedBox(width: 12),
            const Text('Search Homework'),
          ],
        ),
        content: const Text(
          'Search functionality is under development and will be available soon!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSubmitDialog(BuildContext context, Map<String, dynamic> homework) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _SubmitHomeworkBottomSheet(homework: homework),
    );
  }
}

class _SubmitHomeworkBottomSheet extends StatefulWidget {
  final Map<String, dynamic> homework;

  const _SubmitHomeworkBottomSheet({required this.homework});

  @override
  State<_SubmitHomeworkBottomSheet> createState() =>
      _SubmitHomeworkBottomSheetState();
}

class _SubmitHomeworkBottomSheetState
    extends State<_SubmitHomeworkBottomSheet> {
  File? _selectedFile;
  String? _fileName;
  bool _isUploading = false;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        PlatformFile file = result.files.first;

        // Check file size (limit to 10MB)
        if (file.size > 10 * 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('File size must be less than 10MB'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        setState(() {
          _selectedFile = File(file.path!);
          _fileName = file.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitHomework() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a PDF file to submit'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      // Simulate file upload delay
      await Future.delayed(const Duration(seconds: 2));

      // In a real app, you would upload the file to your server here
      // Example:
      // final formData = FormData.fromMap({
      //   'homework_id': widget.homework['id'],
      //   'file': await MultipartFile.fromFile(_selectedFile!.path),
      //   'notes': _notesController.text,
      // });
      // await dio.post('/api/submit-homework', data: formData);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Text('Homework submitted successfully!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting homework: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.upload_file,
                      color: AppColors.success,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Submit Homework',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.homework['title'] as String,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // File Upload Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selectedFile != null
                        ? AppColors.success
                        : Colors.grey.shade300,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedFile != null
                      ? AppColors.success.withOpacity(0.05)
                      : Colors.grey.shade50,
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedFile != null
                          ? Icons.picture_as_pdf
                          : Icons.upload_file,
                      size: 48,
                      color: _selectedFile != null
                          ? AppColors.success
                          : Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    if (_selectedFile != null) ...[
                      Text(
                        _fileName ?? 'Selected file',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(_selectedFile!.lengthSync() / 1024 / 1024).toStringAsFixed(2)} MB',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ] else ...[
                      Text(
                        'Select PDF file to upload',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Maximum file size: 10MB',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _pickFile,
                      icon: Icon(
                        _selectedFile != null
                            ? Icons.refresh
                            : Icons.folder_open,
                        size: 20,
                      ),
                      label: Text(
                        _selectedFile != null ? 'Change File' : 'Choose File',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.info,
                        side: BorderSide(color: AppColors.info),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Notes Section
              Text(
                'Additional Notes (Optional)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText:
                      'Add any notes or comments about your submission...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.info, width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _submitHomework,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    disabledBackgroundColor: Colors.grey.shade300,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: _isUploading ? 0 : 2,
                  ),
                  child: _isUploading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Uploading...',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'Submit Homework',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),

              // Guidelines
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 20,
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Submission Guidelines',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Only PDF files are accepted\n'
                      '• Maximum file size is 10MB\n'
                      '• Make sure your work is clearly visible\n'
                      '• Include your name on the document',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
