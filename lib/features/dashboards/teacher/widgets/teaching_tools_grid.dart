import 'package:flutter/material.dart';
import '../../../../core/theme.dart';
import '../../../attendance/teacher_attendance_screen.dart';
import '../../../assignments/teacher_assignments_screen.dart';
import '../../../exam/teacher_exam_management_screen.dart';

class TeachingToolsGrid extends StatelessWidget {
  const TeachingToolsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      {
        'title': 'Attendance',
        'subtitle': 'Mark student attendance',
        'icon': Icons.fact_check_rounded,
        'color': AppColors.success,
      },
      {
        'title': 'Assignments',
        'subtitle': 'Create & manage homework',
        'icon': Icons.assignment_add,
        'color': AppColors.warning,
      },
      {
        'title': 'Exams',
        'subtitle': 'Schedule & grade exams',
        'icon': Icons.quiz_rounded,
        'color': AppColors.info,
      },
      {
        'title': 'Students',
        'subtitle': 'View student profiles',
        'icon': Icons.people_rounded,
        'color': AppColors.primary,
      },
      {
        'title': 'Gradebook',
        'subtitle': 'Manage grades & reports',
        'icon': Icons.grade_rounded,
        'color': AppColors.secondary,
      },
      {
        'title': 'Messages',
        'subtitle': 'Chat with parents',
        'icon': Icons.chat_rounded,
        'color': AppColors.error,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2, // Increased from 1.1 to give more height
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return TeachingToolCard(
          feature: feature,
          onTap: () => _handleFeatureTap(context, feature['title'] as String),
        );
      },
    );
  }

  void _handleFeatureTap(BuildContext context, String featureTitle) {
    switch (featureTitle) {
      case 'Attendance':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const TeacherAttendanceScreen(),
          ),
        );
        break;
      case 'Assignments':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const TeacherAssignmentsScreen(),
          ),
        );
        break;
      case 'Exams':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const TeacherExamManagementScreen(),
          ),
        );
        break;
      case 'Students':
        // TODO: Navigate to student management screen
        _showComingSoonDialog(context, featureTitle);
        break;
      case 'Gradebook':
        // TODO: Navigate to gradebook screen
        _showComingSoonDialog(context, featureTitle);
        break;
      case 'Messages':
        // TODO: Navigate to messages screen
        _showComingSoonDialog(context, featureTitle);
        break;
    }
  }

  void _showComingSoonDialog(BuildContext context, String featureTitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.construction, color: AppColors.warning),
            const SizedBox(width: 12),
            Text('$featureTitle - Coming Soon'),
          ],
        ),
        content: Text(
          '$featureTitle feature is under development and will be available in future updates!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class TeachingToolCard extends StatelessWidget {
  final Map<String, dynamic> feature;
  final VoidCallback onTap;

  const TeachingToolCard({
    super.key,
    required this.feature,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (feature['color'] as Color).withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (feature['color'] as Color).withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon container
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (feature['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                feature['icon'] as IconData,
                color: feature['color'] as Color,
                size: 28,
              ),
            ),

            const SizedBox(height: 12),

            // Title
            Text(
              feature['title'] as String,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            // Subtitle with flexible height
            Flexible(
              child: Text(
                feature['subtitle'] as String,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
