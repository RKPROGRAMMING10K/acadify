class AppConstants {
  static const String appName = 'Acadify';
  static const String appVersion = '1.0.0';

  // API Configuration
  // For Android Emulator: use 10.0.2.2 instead of localhost
  // For iOS Simulator: use localhost
  // For physical device: use your computer's IP address
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  static const String authLoginEndpoint = '/auth/login';
  static const String authLogoutEndpoint = '/auth/logout';
  static const String authMeEndpoint = '/auth/me';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String roleKey = 'user_role';

  // Routes
  static const String splashRoute = '/splash';
  static const String loginRoute = '/login';
  static const String studentDashboardRoute = '/student';
  static const String parentDashboardRoute = '/parent';
  static const String teacherDashboardRoute = '/teacher';
  static const String adminDashboardRoute = '/admin';

  // User Roles
  static const String studentRole = 'student';
  static const String parentRole = 'parent';
  static const String teacherRole = 'teacher';
  static const String adminRole = 'admin';
}
