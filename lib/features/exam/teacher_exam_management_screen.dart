import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../models/exam_models.dart';
import '../../providers/exam_providers.dart';
import 'widgets/exam_app_bar.dart';
import 'widgets/exam_stats_card.dart';
import 'widgets/exam_search_bar.dart';
import 'widgets/exam_card.dart';
import 'widgets/exam_create_dialog.dart';

class TeacherExamManagementScreen extends ConsumerStatefulWidget {
  const TeacherExamManagementScreen({super.key});

  @override
  ConsumerState<TeacherExamManagementScreen> createState() =>
      _TeacherExamManagementScreenState();
}

class _TeacherExamManagementScreenState
    extends ConsumerState<TeacherExamManagementScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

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
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exams = ref.watch(examProvider);

    final filteredExams = _getFilteredExams(exams);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: ExamAppBar(onExport: _exportExams, onAnalytics: _showAnalytics),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Stats Card
            ExamStatsCard(exams: exams),

            // Search Bar
            ExamSearchBar(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              onClear: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
            ),

            const SizedBox(height: 16),

            // Exams List
            Expanded(
              child: filteredExams.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredExams.length,
                      itemBuilder: (context, index) {
                        final exam = filteredExams[index];
                        return ExamCard(
                          exam: exam,
                          onTap: () => _viewExamDetails(exam),
                          onEdit: () => _editExam(exam),
                          onDelete: () => _deleteExam(exam),
                          onViewResults: () => _viewResults(exam),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(theme),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.assignment, size: 50, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            'No Exams Found',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first exam to get started',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: _createNewExam,
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  List<Exam> _getFilteredExams(List<Exam> exams) {
    if (_searchQuery.isEmpty) return exams;

    return exams.where((exam) {
      return exam.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          exam.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          exam.examType.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _createNewExam() {
    showDialog(
      context: context,
      builder: (context) => const ExamCreateDialog(),
    );
  }

  void _editExam(Exam exam) {
    showDialog(
      context: context,
      builder: (context) => ExamCreateDialog(existingExam: exam),
    );
  }

  void _deleteExam(Exam exam) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Exam'),
        content: Text('Are you sure you want to delete "${exam.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(examProvider.notifier).deleteExam(exam.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Exam deleted successfully')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _viewExamDetails(Exam exam) {
    // Navigate to exam details screen - placeholder for now
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Viewing details for ${exam.title}')),
    );
  }

  void _viewResults(Exam exam) {
    // Navigate to results screen using GoRouter
    context.pushNamed('grade-posting', extra: exam);
  }

  void _exportExams() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export functionality coming soon')),
    );
  }

  void _showAnalytics() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Analytics functionality coming soon')),
    );
  }
}
