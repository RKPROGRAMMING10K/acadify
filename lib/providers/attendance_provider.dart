import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attendance_models.dart';

// Sample data provider for teacher's classes
final teacherClassesProvider = StateProvider<List<SchoolClass>>((ref) {
  // Sample data - in real app, this would come from API
  return [
    SchoolClass(
      id: '1',
      name: 'Class 1',
      section: 'A',
      subject: 'Mathematics',
      teacherId: 'teacher1',
      timeSlot: '09:00 - 10:00 AM',
      students: [
        const Student(
          id: '1',
          name: 'Alice Johnson',
          rollNumber: '001',
          classId: '1',
          parentContact: '+1234567890',
        ),
        const Student(
          id: '2',
          name: 'Bob Smith',
          rollNumber: '002',
          classId: '1',
          parentContact: '+1234567891',
        ),
        const Student(
          id: '3',
          name: 'Carol Williams',
          rollNumber: '003',
          classId: '1',
          parentContact: '+1234567892',
        ),
        const Student(
          id: '4',
          name: 'David Brown',
          rollNumber: '004',
          classId: '1',
          parentContact: '+1234567893',
        ),
        const Student(
          id: '5',
          name: 'Emma Davis',
          rollNumber: '005',
          classId: '1',
          parentContact: '+1234567894',
        ),
      ],
    ),
    SchoolClass(
      id: '2',
      name: 'Class 2',
      section: 'B',
      subject: 'Science',
      teacherId: 'teacher1',
      timeSlot: '10:30 - 11:30 AM',
      students: [
        const Student(
          id: '6',
          name: 'Frank Miller',
          rollNumber: '001',
          classId: '2',
          parentContact: '+1234567895',
        ),
        const Student(
          id: '7',
          name: 'Grace Wilson',
          rollNumber: '002',
          classId: '2',
          parentContact: '+1234567896',
        ),
        const Student(
          id: '8',
          name: 'Henry Moore',
          rollNumber: '003',
          classId: '2',
          parentContact: '+1234567897',
        ),
        const Student(
          id: '9',
          name: 'Ivy Taylor',
          rollNumber: '004',
          classId: '2',
          parentContact: '+1234567898',
        ),
      ],
    ),
    SchoolClass(
      id: '3',
      name: 'Class 5',
      section: 'A',
      subject: 'English',
      teacherId: 'teacher1',
      timeSlot: '01:00 - 02:00 PM',
      students: [
        const Student(
          id: '10',
          name: 'Jack Anderson',
          rollNumber: '001',
          classId: '3',
          parentContact: '+1234567899',
        ),
        const Student(
          id: '11',
          name: 'Kate Thomas',
          rollNumber: '002',
          classId: '3',
          parentContact: '+1234567800',
        ),
        const Student(
          id: '12',
          name: 'Leo Jackson',
          rollNumber: '003',
          classId: '3',
          parentContact: '+1234567801',
        ),
        const Student(
          id: '13',
          name: 'Mia White',
          rollNumber: '004',
          classId: '3',
          parentContact: '+1234567802',
        ),
        const Student(
          id: '14',
          name: 'Noah Harris',
          rollNumber: '005',
          classId: '3',
          parentContact: '+1234567803',
        ),
        const Student(
          id: '15',
          name: 'Olivia Martin',
          rollNumber: '006',
          classId: '3',
          parentContact: '+1234567804',
        ),
      ],
    ),
    SchoolClass(
      id: '4',
      name: 'Class 10',
      section: 'A',
      subject: 'Physics',
      teacherId: 'teacher1',
      timeSlot: '02:30 - 03:30 PM',
      students: [
        const Student(
          id: '16',
          name: 'Paul Thompson',
          rollNumber: '001',
          classId: '4',
          parentContact: '+1234567805',
        ),
        const Student(
          id: '17',
          name: 'Quinn Garcia',
          rollNumber: '002',
          classId: '4',
          parentContact: '+1234567806',
        ),
        const Student(
          id: '18',
          name: 'Ruby Martinez',
          rollNumber: '003',
          classId: '4',
          parentContact: '+1234567807',
        ),
        const Student(
          id: '19',
          name: 'Sam Rodriguez',
          rollNumber: '004',
          classId: '4',
          parentContact: '+1234567808',
        ),
        const Student(
          id: '20',
          name: 'Tara Lewis',
          rollNumber: '005',
          classId: '4',
          parentContact: '+1234567809',
        ),
      ],
    ),
  ];
});

// Current attendance session provider
final currentAttendanceSessionProvider =
    StateNotifierProvider<AttendanceSessionNotifier, AttendanceSession?>((ref) {
      return AttendanceSessionNotifier();
    });

class AttendanceSessionNotifier extends StateNotifier<AttendanceSession?> {
  AttendanceSessionNotifier() : super(null);

  void startSession(SchoolClass schoolClass, DateTime date) {
    state = AttendanceSession.fromClass(schoolClass, date);
  }

  void markAttendance(
    String studentId,
    AttendanceStatus status, {
    String? reason,
  }) {
    if (state == null) return;

    final record = AttendanceRecord(
      id: '${studentId}_${state!.date.millisecondsSinceEpoch}',
      studentId: studentId,
      classId: state!.classId,
      teacherId: 'teacher1', // In real app, get from auth provider
      date: state!.date,
      status: status,
      reason: reason,
      createdAt: DateTime.now(),
    );

    final updatedRecords = Map<String, AttendanceRecord>.from(state!.records);
    updatedRecords[studentId] = record;

    state = state!.copyWith(records: updatedRecords);
  }

  void removeAttendance(String studentId) {
    if (state == null) return;

    final updatedRecords = Map<String, AttendanceRecord>.from(state!.records);
    updatedRecords.remove(studentId);

    state = state!.copyWith(records: updatedRecords);
  }

  Future<bool> submitAttendance() async {
    if (state == null) return false;

    try {
      // In real app, submit to API
      await Future.delayed(const Duration(seconds: 1));

      state = state!.copyWith(isSubmitted: true);
      return true;
    } catch (e) {
      return false;
    }
  }

  void clearSession() {
    state = null;
  }

  bool hasAttendanceForStudent(String studentId) {
    return state?.records.containsKey(studentId) ?? false;
  }

  AttendanceRecord? getAttendanceForStudent(String studentId) {
    return state?.records[studentId];
  }
}

// Provider for attendance history
final attendanceHistoryProvider =
    StateNotifierProvider<AttendanceHistoryNotifier, List<AttendanceSession>>((
      ref,
    ) {
      return AttendanceHistoryNotifier();
    });

class AttendanceHistoryNotifier extends StateNotifier<List<AttendanceSession>> {
  AttendanceHistoryNotifier() : super([]);

  void addSession(AttendanceSession session) {
    state = [...state, session];
  }

  void updateSession(AttendanceSession updatedSession) {
    state = state.map((session) {
      return session.classId == updatedSession.classId &&
              session.date == updatedSession.date
          ? updatedSession
          : session;
    }).toList();
  }

  List<AttendanceSession> getSessionsForClass(String classId) {
    return state.where((session) => session.classId == classId).toList();
  }

  List<AttendanceSession> getSessionsForDate(DateTime date) {
    return state
        .where(
          (session) =>
              session.date.day == date.day &&
              session.date.month == date.month &&
              session.date.year == date.year,
        )
        .toList();
  }
}

// Provider for selected date
final selectedAttendanceDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

// Provider for selected class
final selectedClassProvider = StateProvider<SchoolClass?>((ref) {
  return null;
});
