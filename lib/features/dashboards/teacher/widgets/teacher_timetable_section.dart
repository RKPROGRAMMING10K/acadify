import 'package:flutter/material.dart';
import '../../../../core/theme.dart';
import '../../../timetable/timetable_screen.dart';

class TeacherTimetableSection extends StatelessWidget {
  final ThemeData theme;

  const TeacherTimetableSection({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Today\'s Schedule',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TimetableScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.arrow_forward, size: 16),
              label: const Text('View All'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.teacherColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTimetableCard(context),
      ],
    );
  }

  Widget _buildTimetableCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            AppColors.teacherColor.withOpacity(0.02),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.teacherColor.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.teacherColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          ScheduleItem(
            time: '09:00 - 10:00',
            subject: 'Mathematics',
            className: 'Class 10A',
            color: AppColors.primary,
            isCurrent: true,
          ),
          const SizedBox(height: 16),
          ScheduleItem(
            time: '10:15 - 11:15',
            subject: 'Physics',
            className: 'Class 12B',
            color: AppColors.success,
            isCurrent: false,
          ),
          const SizedBox(height: 16),
          ScheduleItem(
            time: '11:30 - 12:30',
            subject: 'Chemistry',
            className: 'Class 11A',
            color: AppColors.warning,
            isCurrent: false,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TimetableScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.schedule),
                  label: const Text('View Full Schedule'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.teacherColor,
                    side: BorderSide(color: AppColors.teacherColor),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ScheduleItem extends StatelessWidget {
  final String time;
  final String subject;
  final String className;
  final Color color;
  final bool isCurrent;

  const ScheduleItem({
    super.key,
    required this.time,
    required this.subject,
    required this.className,
    required this.color,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: isCurrent ? AppColors.teacherColor : color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      subject,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isCurrent
                            ? AppColors.teacherColor
                            : Colors.grey.shade800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isCurrent) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.teacherColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Next',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.teacherColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                '$className • $time',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.schedule, color: color, size: 16),
        ),
      ],
    );
  }
}
