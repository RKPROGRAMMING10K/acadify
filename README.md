
# Acadify

A Flutter School/College Management System with role-based authentication using Appwrite and Riverpod.

## Features

- **Role-based Authentication**: Student, Parent, Teacher, Admin dashboards
- **Cross-platform**: Android & iOS support
- **State Management**: Riverpod for reactive state management
- **Backend**: Appwrite for authentication and database
- **Navigation**: GoRouter for type-safe routing
- **UI/UX**: Material Design 3 with custom theming

## Architecture

```
lib/
├── core/                    # Core configuration
│   ├── constants.dart       # App constants
│   ├── theme.dart          # Material 3 theme
│   └── routing.dart        # GoRouter configuration
├── features/               # Feature modules
│   ├── auth/               # Authentication screens
│   └── dashboards/         # Role-specific dashboards
│       ├── student/
│       ├── parent/
│       ├── teacher/
│       └── admin/
├── models/                 # Data models
├── providers/              # Riverpod providers
├── services/               # Business logic services
└── widgets/                # Reusable UI components
```

## Setup Instructions

### 1. Appwrite Setup

1. Create an [Appwrite](https://appwrite.io/) account
2. Create a new project
3. Create a database with a `users` collection:

```json
{
  "userId": "string",
  "email": "string", 
  "role": "enum(student, parent, teacher, admin)",
  "schoolId": "string",
  "status": "active|inactive",
  "name": "string",
  "phoneNumber": "string"
}
```

4. Configure authentication with email/password
5. Update `lib/core/constants.dart` with your Appwrite credentials:

```dart
static const String appwriteProjectId = 'YOUR_PROJECT_ID';
static const String appwriteEndpoint = 'https://cloud.appwrite.io/v1';
static const String appwriteDatabaseId = 'YOUR_DATABASE_ID';
```

### 2. Flutter Setup

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run
```

## User Roles & Features

### Student Dashboard
- View attendance record
- Check homework assignments  
- View exam schedules and results
- Read school notices
- Access class timetable

### Parent Dashboard
- Monitor child's attendance
- Check fee payment status
- View child's exam results
- Receive school notifications
- Communicate with teachers

### Teacher Dashboard  
- Mark student attendance
- Create and assign homework
- Schedule exams and enter grades
- View student records
- Manage class schedules

### Admin Dashboard
- Manage user accounts (create students, teachers, parents)
- Manage classes and subjects
- Send system-wide notices
- Generate reports and analytics
- Configure system settings

## Authentication Flow

1. **Splash Screen**: Checks authentication status
2. **Login Screen**: Email/password authentication via Appwrite
3. **Role Detection**: Fetches user profile and role from database
4. **Dashboard Routing**: Redirects to appropriate dashboard based on role
5. **Session Persistence**: Maintains login state across app restarts

## State Management

- **AuthProvider**: Handles login/logout and session management
- **UserProvider**: Manages user profile and role data
- **Router**: Role-based navigation and route protection

## Development

- **Theme**: Customizable Material 3 theme in `core/theme.dart`
- **Constants**: Centralized configuration in `core/constants.dart`
- **Error Handling**: Comprehensive error handling with user-friendly messages
- **Responsive Design**: Adaptive layouts for different screen sizes

## Security

- No public user registration (admin-created accounts only)
- Secure session management with Appwrite
- Role-based access control
- Input validation and sanitization

---

Built with ❤️ using Flutter, Riverpod, and Appwrite