import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/assignment_models.dart';
import '../../models/attendance_models.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/attendance_provider.dart';
import 'create_assignment_screen.dart';

class AssignmentDetailsScreen extends ConsumerStatefulWidget {
  final Assignment assignment;

  const AssignmentDetailsScreen({super.key, required this.assignment});

  @override
  ConsumerState<AssignmentDetailsScreen> createState() =>
      _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState
    extends ConsumerState<AssignmentDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assignment = widget.assignment;
    final submissions = ref.watch(
      assignmentSubmissionsForAssignmentProvider(assignment.id),
    );
    final classes = ref.watch(teacherClassesProvider);
    final subjects = ref.watch(subjectsProvider);

    final schoolClass = classes.firstWhere((c) => c.id == assignment.classId);
    final subject = subjects.firstWhere((s) => s.id == assignment.subjectId);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(assignment),
      body: Column(
        children: [
          _buildAssignmentHeader(assignment, schoolClass, subject, submissions),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDetailsTab(assignment, schoolClass, subject),
                _buildSubmissionsTab(assignment, submissions, schoolClass),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: assignment.isDraft
          ? FloatingActionButton.extended(
              onPressed: () {
                ref
                    .read(assignmentsProvider.notifier)
                    .publishAssignment(assignment.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Assignment published successfully!'),
                  ),
                );
              },
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.publish),
              label: const Text('Publish'),
            )
          : null,
    );
  }

  PreferredSizeWidget _buildAppBar(Assignment assignment) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      title: Text(
        assignment.title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      actions: [
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CreateAssignmentScreen(assignment: assignment),
              ),
            );
          },
          icon: const Icon(Icons.edit),
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'delete':
                _showDeleteDialog(assignment);
                break;
              case 'duplicate':
                _duplicateAssignment(assignment);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'duplicate',
              child: Row(
                children: [
                  Icon(Icons.copy),
                  SizedBox(width: 8),
                  Text('Duplicate'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAssignmentHeader(
    Assignment assignment,
    dynamic schoolClass,
    Subject subject,
    List<AssignmentSubmission> submissions,
  ) {
    final totalStudents = schoolClass.students.length;
    final submittedCount = submissions.length;
    final gradedCount = submissions.where((s) => s.isGraded).length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusBadge(assignment.status),
              _buildPriorityBadge(assignment.priority),
            ],
          ),
          const SizedBox(height: 16),

          // Class and Subject
          Row(
            children: [
              _buildInfoChip(
                'Class ${schoolClass.name}',
                Icons.class_,
                AppColors.primary,
              ),
              const SizedBox(width: 8),
              _buildInfoChip(
                subject.name,
                Icons.book,
                Color(int.parse('0xFF${subject.color!.substring(1)}')),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Due date and marks
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: assignment.isOverdue
                          ? AppColors.error
                          : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Due: ${DateFormat('MMM dd, yyyy - HH:mm').format(assignment.dueDate)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: assignment.isOverdue
                            ? AppColors.error
                            : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.stars, size: 16, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    '${assignment.maxMarks} marks',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (assignment.isPublished) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatCard(
                  'Total Students',
                  totalStudents.toString(),
                  Icons.people,
                  AppColors.info,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  'Submitted',
                  submittedCount.toString(),
                  Icons.assignment_turned_in,
                  AppColors.success,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  'Graded',
                  gradedCount.toString(),
                  Icons.grade,
                  AppColors.warning,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.primary,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'Details'),
          Tab(text: 'Submissions'),
        ],
      ),
    );
  }

  Widget _buildDetailsTab(
    Assignment assignment,
    dynamic schoolClass,
    Subject subject,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.description, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    assignment.description,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Assignment Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    'Created',
                    DateFormat(
                      'MMM dd, yyyy - HH:mm',
                    ).format(assignment.createdAt),
                  ),
                  _buildInfoRow(
                    'Due Date',
                    DateFormat(
                      'MMM dd, yyyy - HH:mm',
                    ).format(assignment.dueDate),
                  ),
                  if (assignment.publishedAt != null)
                    _buildInfoRow(
                      'Published',
                      DateFormat(
                        'MMM dd, yyyy - HH:mm',
                      ).format(assignment.publishedAt!),
                    ),
                  _buildInfoRow('Maximum Marks', '${assignment.maxMarks}'),
                  _buildInfoRow('Priority', assignment.priorityText),
                  _buildInfoRow(
                    'Late Submission',
                    assignment.allowLateSubmission ? 'Allowed' : 'Not Allowed',
                  ),
                  if (assignment.allowLateSubmission &&
                      assignment.latePenaltyPercent != null)
                    _buildInfoRow(
                      'Late Penalty',
                      '${assignment.latePenaltyPercent}%',
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionsTab(
    Assignment assignment,
    List<AssignmentSubmission> submissions,
    dynamic schoolClass,
  ) {
    if (!assignment.isPublished) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.visibility_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Publish assignment to view submissions',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (submissions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No submissions yet',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: submissions.length,
      itemBuilder: (context, index) {
        final submission = submissions[index];
        final student = schoolClass.students.firstWhere(
          (s) => s.id == submission.studentId,
        );
        return _buildSubmissionCard(submission, student, assignment);
      },
    );
  }

  Widget _buildSubmissionCard(
    AssignmentSubmission submission,
    Student student,
    Assignment assignment,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Roll No: ${student.rollNumber}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildSubmissionStatusBadge(submission.status),
              ],
            ),
            const SizedBox(height: 12),

            Text(
              'Submitted: ${DateFormat('MMM dd, yyyy - HH:mm').format(submission.submittedAt)}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),

            if (submission.content != null &&
                submission.content!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                submission.content!,
                style: const TextStyle(fontSize: 14),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            if (submission.attachments.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: submission.attachments.map((attachment) {
                  return Chip(
                    label: Text(
                      attachment,
                      style: const TextStyle(fontSize: 12),
                    ),
                    avatar: const Icon(Icons.attachment, size: 16),
                    backgroundColor: Colors.grey.shade100,
                  );
                }).toList(),
              ),
            ],

            if (submission.isGraded) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.success.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Graded',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                        Text(
                          '${submission.marksObtained}/${assignment.maxMarks}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                    if (submission.feedback != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Feedback: ${submission.feedback}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _showGradingDialog(submission, assignment),
                icon: const Icon(Icons.grade, size: 16),
                label: const Text('Grade Submission'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubmissionStatusBadge(SubmissionStatus status) {
    Color color;
    switch (status) {
      case SubmissionStatus.submitted:
        color = AppColors.info;
        break;
      case SubmissionStatus.late:
        color = AppColors.warning;
        break;
      case SubmissionStatus.graded:
        color = AppColors.success;
        break;
      case SubmissionStatus.notSubmitted:
        color = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        _getStatusText(status),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(AssignmentStatus status) {
    Color color;
    switch (status) {
      case AssignmentStatus.published:
        color = AppColors.success;
        break;
      case AssignmentStatus.draft:
        color = AppColors.warning;
        break;
      case AssignmentStatus.expired:
        color = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(AssignmentPriority priority) {
    Color color;
    switch (priority) {
      case AssignmentPriority.low:
        color = Colors.blue;
        break;
      case AssignmentPriority.medium:
        color = AppColors.warning;
        break;
      case AssignmentPriority.high:
        color = Colors.orange;
        break;
      case AssignmentPriority.urgent:
        color = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            priority == AssignmentPriority.urgent
                ? Icons.priority_high
                : Icons.flag,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            priority.name.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showGradingDialog(
    AssignmentSubmission submission,
    Assignment assignment,
  ) {
    final marksController = TextEditingController();
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Grade Submission'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: marksController,
              decoration: InputDecoration(
                labelText: 'Marks (out of ${assignment.maxMarks})',
                hintText: 'Enter marks obtained',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: feedbackController,
              decoration: const InputDecoration(
                labelText: 'Feedback (Optional)',
                hintText: 'Enter feedback for student',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final marks = int.tryParse(marksController.text);
              if (marks != null && marks >= 0 && marks <= assignment.maxMarks) {
                ref
                    .read(assignmentSubmissionsProvider.notifier)
                    .gradeSubmission(
                      submission.id,
                      marks,
                      feedbackController.text.trim(),
                      'teacher1', // In real app, get from auth
                    );
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Submission graded successfully!'),
                  ),
                );
              }
            },
            child: const Text('Grade'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(Assignment assignment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Assignment'),
        content: const Text(
          'Are you sure you want to delete this assignment? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(assignmentsProvider.notifier)
                  .deleteAssignment(assignment.id);
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to assignments list
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Assignment deleted successfully!'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _duplicateAssignment(Assignment assignment) {
    final duplicatedAssignment = assignment.copyWith(
      id: 'assign_${DateTime.now().millisecondsSinceEpoch}',
      title: '${assignment.title} (Copy)',
      createdAt: DateTime.now(),
      publishedAt: null,
      status: AssignmentStatus.draft,
    );

    ref.read(assignmentsProvider.notifier).addAssignment(duplicatedAssignment);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Assignment duplicated successfully!')),
    );
  }

  String _getStatusText(SubmissionStatus status) {
    switch (status) {
      case SubmissionStatus.notSubmitted:
        return 'Not Submitted';
      case SubmissionStatus.submitted:
        return 'Submitted';
      case SubmissionStatus.late:
        return 'Late Submission';
      case SubmissionStatus.graded:
        return 'Graded';
    }
  }
}
