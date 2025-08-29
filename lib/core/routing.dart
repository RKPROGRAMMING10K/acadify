import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../providers/auth_provider.dart';
import '../features/auth/splash_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/dashboards/student/student_dashboard.dart';
import '../features/dashboards/parent/parent_dashboard.dart';
import '../features/dashboards/teacher/teacher_dashboard.dart';
import '../features/dashboards/admin/admin_dashboard.dart';
import '../features/exam/teacher_exam_management_screen.dart';
import '../features/exam/create_exam_screen.dart';
import '../features/exam/exam_screen.dart';
import '../features/exam/grade_posting_screen.dart';
import '../models/exam_models.dart';

// Router Provider
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppConstants.splashRoute,
    redirect: (context, state) {
      final isLoading = authState.status == AuthStatus.loading;
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final role = authState.role;

      // Show splash while loading
      if (isLoading) {
        return AppConstants.splashRoute;
      }

      // If not authenticated and not on login page, go to login
      if (!isAuthenticated && state.fullPath != AppConstants.loginRoute) {
        return AppConstants.loginRoute;
      }

      // If authenticated and on splash or login, redirect to appropriate dashboard
      if (isAuthenticated &&
          (state.fullPath == AppConstants.splashRoute ||
              state.fullPath == AppConstants.loginRoute)) {
        switch (role) {
          case AppConstants.studentRole:
            return AppConstants.studentDashboardRoute;
          case AppConstants.parentRole:
            return AppConstants.parentDashboardRoute;
          case AppConstants.teacherRole:
            return AppConstants.teacherDashboardRoute;
          case AppConstants.adminRole:
            return AppConstants.adminDashboardRoute;
          default:
            return AppConstants.loginRoute;
        }
      }

      // If authenticated but trying to access wrong dashboard for role
      if (isAuthenticated) {
        final currentPath = state.fullPath ?? '';
        switch (role) {
          case AppConstants.studentRole:
            if (!currentPath.startsWith(AppConstants.studentDashboardRoute)) {
              return AppConstants.studentDashboardRoute;
            }
            break;
          case AppConstants.parentRole:
            if (!currentPath.startsWith(AppConstants.parentDashboardRoute)) {
              return AppConstants.parentDashboardRoute;
            }
            break;
          case AppConstants.teacherRole:
            if (!currentPath.startsWith(AppConstants.teacherDashboardRoute)) {
              return AppConstants.teacherDashboardRoute;
            }
            break;
          case AppConstants.adminRole:
            if (!currentPath.startsWith(AppConstants.adminDashboardRoute)) {
              return AppConstants.adminDashboardRoute;
            }
            break;
        }
      }

      return null; // No redirect needed
    },
    routes: [
      // Splash Screen
      GoRoute(
        path: AppConstants.splashRoute,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Login Screen
      GoRoute(
        path: AppConstants.loginRoute,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Student Dashboard
      GoRoute(
        path: AppConstants.studentDashboardRoute,
        name: 'student-dashboard',
        builder: (context, state) => const StudentDashboard(),
        routes: [
          // Student Exam Routes
          GoRoute(
            path: '/exams',
            name: 'student-exams',
            builder: (context, state) => const ExamScreen(),
          ),
        ],
      ),

      // Parent Dashboard
      GoRoute(
        path: AppConstants.parentDashboardRoute,
        name: 'parent-dashboard',
        builder: (context, state) => const ParentDashboard(),
        routes: [
          // Add parent sub-routes here
        ],
      ),

      // Teacher Dashboard
      GoRoute(
        path: AppConstants.teacherDashboardRoute,
        name: 'teacher-dashboard',
        builder: (context, state) => const TeacherDashboard(),
        routes: [
          // Exam Management Routes
          GoRoute(
            path: '/exam-management',
            name: 'exam-management',
            builder: (context, state) => const TeacherExamManagementScreen(),
          ),
          GoRoute(
            path: '/create-exam',
            name: 'create-exam',
            builder: (context, state) => const CreateExamScreen(),
          ),
          GoRoute(
            path: '/edit-exam',
            name: 'edit-exam',
            builder: (context, state) {
              final exam = state.extra as Exam?;
              return CreateExamScreen(existingExam: exam);
            },
          ),
          GoRoute(
            path: '/grade-posting',
            name: 'grade-posting',
            builder: (context, state) {
              final exam = state.extra as Exam;
              return GradePostingScreen(exam: exam);
            },
          ),
        ],
      ),

      // Admin Dashboard
      GoRoute(
        path: AppConstants.adminDashboardRoute,
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboard(),
        routes: [
          // Add admin sub-routes here
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.fullPath}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppConstants.loginRoute),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    ),
  );
});
