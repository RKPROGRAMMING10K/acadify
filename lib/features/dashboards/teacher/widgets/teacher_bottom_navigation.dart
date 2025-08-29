import 'package:flutter/material.dart';
import '../../../../core/theme.dart';
import '../../../timetable/timetable_screen.dart';
import '../../../homework/homework_screen.dart';
import '../../../profile/student_profile_screen.dart';

class TeacherBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const TeacherBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey.shade50, Colors.white],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.teacherColor.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: AppColors.teacherColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TeacherNavItem(
              unselectedIcon: Icons.dashboard_outlined,
              selectedIcon: Icons.dashboard,
              label: 'Dashboard',
              index: 0,
              isSelected: selectedIndex == 0,
              onTap: () => _handleNavTap(context, 0),
            ),
            TeacherNavItem(
              unselectedIcon: Icons.schedule_outlined,
              selectedIcon: Icons.schedule,
              label: 'Schedule',
              index: 1,
              isSelected: selectedIndex == 1,
              onTap: () => _handleNavTap(context, 1),
            ),
            TeacherNavItem(
              unselectedIcon: Icons.assignment_outlined,
              selectedIcon: Icons.assignment,
              label: 'Homework',
              index: 2,
              isSelected: selectedIndex == 2,
              onTap: () => _handleNavTap(context, 2),
            ),
            TeacherNavItem(
              unselectedIcon: Icons.person_outline,
              selectedIcon: Icons.person,
              label: 'Profile',
              index: 3,
              isSelected: selectedIndex == 3,
              onTap: () => _handleNavTap(context, 3),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNavTap(BuildContext context, int index) {
    onItemSelected(index);

    switch (index) {
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TimetableScreen()),
        );
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const HomeworkScreen()),
        );
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const StudentProfileScreen()),
        );
        break;
    }
  }
}

class TeacherNavItem extends StatelessWidget {
  final IconData unselectedIcon;
  final IconData selectedIcon;
  final String label;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  const TeacherNavItem({
    super.key,
    required this.unselectedIcon,
    required this.selectedIcon,
    required this.label,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.teacherColor.withOpacity(0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  isSelected ? selectedIcon : unselectedIcon,
                  key: ValueKey(isSelected),
                  color: isSelected
                      ? AppColors.teacherColor
                      : Colors.grey.shade600,
                  size: 22,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: isSelected
                      ? AppColors.teacherColor
                      : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 11,
                ),
                child: Text(
                  label,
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
}
