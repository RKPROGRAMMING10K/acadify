import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exam_models.dart';

// Current teacher provider (mock - in real app would come from authentication)
final currentTeacherProvider = StateProvider<Teacher>((ref) {
  return Teacher(
    id: 'teacher_1',
    name: 'Dr. Sarah Johnson',
    email: 'sarah.johnson@school.edu',
    subjects: ['Mathematics', 'Physics'],
    classes: ['12th-A', '12th-B', '11th-A'],
    department: 'Science',
  );
});

// Classes provider
final classesProvider = StateNotifierProvider<ClassesNotifier, List<ClassInfo>>(
  (ref) {
    return ClassesNotifier();
  },
);

// Teachers provider
final teachersProvider = StateNotifierProvider<TeachersNotifier, List<Teacher>>(
  (ref) {
    return TeachersNotifier();
  },
);

// Mock data for demonstration - In real app, this would connect to API/Database
final examProvider = StateNotifierProvider<ExamNotifier, List<Exam>>((ref) {
  return ExamNotifier();
});

final examResultsProvider =
    StateNotifierProvider<ExamResultsNotifier, List<ExamResult>>((ref) {
      return ExamResultsNotifier();
    });

final studentsProvider = StateNotifierProvider<StudentsNotifier, List<Student>>(
  (ref) {
    return StudentsNotifier();
  },
);

final selectedExamProvider = StateProvider<Exam?>((ref) => null);

final examStatisticsProvider = FutureProvider.family<ExamStatistics, String>((
  ref,
  examId,
) async {
  final results = ref.watch(examResultsProvider);
  final examResults = results
      .where((result) => result.examId == examId)
      .toList();

  if (examResults.isEmpty) {
    return ExamStatistics(
      examId: examId,
      totalStudents: 0,
      presentStudents: 0,
      absentStudents: 0,
      averageMarks: 0,
      highestMarks: 0,
      lowestMarks: 0,
      gradeDistribution: {},
      passPercentage: 0,
    );
  }

  final presentResults = examResults
      .where((result) => !result.isAbsent)
      .toList();
  final totalStudents = examResults.length;
  final presentStudents = presentResults.length;
  final absentStudents = totalStudents - presentStudents;

  double averageMarks = 0;
  double highestMarks = 0;
  double lowestMarks = 0;
  Map<String, int> gradeDistribution = {};
  int passingStudents = 0;

  if (presentResults.isNotEmpty) {
    final marks = presentResults.map((r) => r.obtainedMarks).toList();
    averageMarks = marks.reduce((a, b) => a + b) / marks.length;
    highestMarks = marks.reduce((a, b) => a > b ? a : b);
    lowestMarks = marks.reduce((a, b) => a < b ? a : b);

    for (final result in presentResults) {
      final grade = result.grade;
      gradeDistribution[grade] = (gradeDistribution[grade] ?? 0) + 1;
      if (GradeScale.isPassing(grade)) {
        passingStudents++;
      }
    }
  }

  final passPercentage = presentStudents > 0
      ? (passingStudents / presentStudents) * 100.0
      : 0.0;

  return ExamStatistics(
    examId: examId,
    totalStudents: totalStudents,
    presentStudents: presentStudents,
    absentStudents: absentStudents,
    averageMarks: averageMarks,
    highestMarks: highestMarks,
    lowestMarks: lowestMarks,
    gradeDistribution: gradeDistribution,
    passPercentage: passPercentage,
  );
});

// Filter providers
final upcomingExamsProvider = Provider<List<Exam>>((ref) {
  final exams = ref.watch(examProvider);
  final now = DateTime.now();
  return exams.where((exam) => exam.examDate.isAfter(now)).toList()
    ..sort((a, b) => a.examDate.compareTo(b.examDate));
});

final pastExamsProvider = Provider<List<Exam>>((ref) {
  final exams = ref.watch(examProvider);
  final now = DateTime.now();
  return exams.where((exam) => exam.examDate.isBefore(now)).toList()
    ..sort((a, b) => b.examDate.compareTo(a.examDate));
});

final examsBySubjectProvider = Provider.family<List<Exam>, String>((
  ref,
  subject,
) {
  final exams = ref.watch(examProvider);
  return exams.where((exam) => exam.subject == subject).toList()
    ..sort((a, b) => b.examDate.compareTo(a.examDate));
});

final studentResultsProvider = Provider.family<List<ExamResult>, String>((
  ref,
  studentId,
) {
  final results = ref.watch(examResultsProvider);
  return results.where((result) => result.studentId == studentId).toList()
    ..sort((a, b) => b.gradedAt.compareTo(a.gradedAt));
});

class ExamNotifier extends StateNotifier<List<Exam>> {
  ExamNotifier() : super(_mockExams);

  void addExam(Exam exam) {
    state = [...state, exam];
  }

  void updateExam(Exam updatedExam) {
    state = state.map((exam) {
      return exam.id == updatedExam.id ? updatedExam : exam;
    }).toList();
  }

  void deleteExam(String examId) {
    state = state.where((exam) => exam.id != examId).toList();
  }

  void publishExam(String examId) {
    state = state.map((exam) {
      return exam.id == examId ? exam.copyWith(isPublished: true) : exam;
    }).toList();
  }

  void unpublishExam(String examId) {
    state = state.map((exam) {
      return exam.id == examId ? exam.copyWith(isPublished: false) : exam;
    }).toList();
  }

  List<Exam> getExamsByTeacher(String teacherId) {
    return state.where((exam) => exam.teacherId == teacherId).toList();
  }

  List<Exam> getUpcomingExams() {
    final now = DateTime.now();
    return state.where((exam) => exam.examDate.isAfter(now)).toList()
      ..sort((a, b) => a.examDate.compareTo(b.examDate));
  }

  List<Exam> getExamsByDateRange(DateTime startDate, DateTime endDate) {
    return state
        .where(
          (exam) =>
              exam.examDate.isAfter(
                startDate.subtract(const Duration(days: 1)),
              ) &&
              exam.examDate.isBefore(endDate.add(const Duration(days: 1))),
        )
        .toList();
  }
}

class ExamResultsNotifier extends StateNotifier<List<ExamResult>> {
  ExamResultsNotifier() : super(_mockResults);

  void addResult(ExamResult result) {
    state = [...state, result];
  }

  void updateResult(ExamResult updatedResult) {
    state = state.map((result) {
      return result.id == updatedResult.id ? updatedResult : result;
    }).toList();
  }

  void addBulkResults(List<ExamResult> results) {
    state = [...state, ...results];
  }

  void deleteResult(String resultId) {
    state = state.where((result) => result.id != resultId).toList();
  }

  List<ExamResult> getResultsByExam(String examId) {
    return state.where((result) => result.examId == examId).toList();
  }

  List<ExamResult> getResultsByStudent(String studentId) {
    return state.where((result) => result.studentId == studentId).toList()
      ..sort((a, b) => b.gradedAt.compareTo(a.gradedAt));
  }

  double getStudentAverageForSubject(String studentId, String subject) {
    final results = state
        .where((result) => result.studentId == studentId && !result.isAbsent)
        .toList();

    if (results.isEmpty) return 0.0;

    final total = results.fold(0.0, (sum, result) => sum + result.percentage);
    return total / results.length;
  }
}

class TeachersNotifier extends StateNotifier<List<Teacher>> {
  TeachersNotifier() : super(_mockTeachers);

  void addTeacher(Teacher teacher) {
    state = [...state, teacher];
  }

  void updateTeacher(Teacher updatedTeacher) {
    state = state.map((teacher) {
      return teacher.id == updatedTeacher.id ? updatedTeacher : teacher;
    }).toList();
  }

  void deleteTeacher(String teacherId) {
    state = state.where((teacher) => teacher.id != teacherId).toList();
  }

  List<Teacher> getTeachersBySubject(String subject) {
    return state
        .where((teacher) => teacher.subjects.contains(subject))
        .toList();
  }

  Teacher? getTeacherById(String teacherId) {
    try {
      return state.firstWhere((teacher) => teacher.id == teacherId);
    } catch (e) {
      return null;
    }
  }
}

class ClassesNotifier extends StateNotifier<List<ClassInfo>> {
  ClassesNotifier() : super(_mockClasses);

  void addClass(ClassInfo classInfo) {
    state = [...state, classInfo];
  }

  void updateClass(ClassInfo updatedClass) {
    state = state.map((classInfo) {
      return classInfo.id == updatedClass.id ? updatedClass : classInfo;
    }).toList();
  }

  void deleteClass(String classId) {
    state = state.where((classInfo) => classInfo.id != classId).toList();
  }

  List<ClassInfo> getClassesByTeacher(String teacherId) {
    return state
        .where((classInfo) => classInfo.classTeacherId == teacherId)
        .toList();
  }

  ClassInfo? getClassById(String classId) {
    try {
      return state.firstWhere((classInfo) => classInfo.id == classId);
    } catch (e) {
      return null;
    }
  }
}

class StudentsNotifier extends StateNotifier<List<Student>> {
  StudentsNotifier() : super(_mockStudents);

  void addStudent(Student student) {
    state = [...state, student];
  }

  void updateStudent(Student updatedStudent) {
    state = state.map((student) {
      return student.id == updatedStudent.id ? updatedStudent : student;
    }).toList();
  }

  void deleteStudent(String studentId) {
    state = state.where((student) => student.id != studentId).toList();
  }

  List<Student> getActiveStudents() {
    return state.where((student) => student.isActive).toList();
  }

  List<Student> getStudentsByClass(String className, String section) {
    return state
        .where(
          (student) =>
              student.className == className &&
              student.section == section &&
              student.isActive,
        )
        .toList();
  }

  Student? getStudentById(String studentId) {
    try {
      return state.firstWhere((student) => student.id == studentId);
    } catch (e) {
      return null;
    }
  }
}

// Mock data for demonstration
final List<Exam> _mockExams = [
  Exam(
    id: 'exam_1',
    title: 'Mathematics Mid-term Exam',
    subject: 'Mathematics',
    examType: 'Mid-term Exam',
    examDate: DateTime(2025, 8, 28),
    startTime: '10:00 AM',
    endTime: '12:00 PM',
    duration: 120,
    room: '101',
    syllabus: 'Chapters 1-5: Algebra, Calculus, Trigonometry',
    maxMarks: 100,
    instructions: 'Answer all questions. Show all working clearly.',
    teacherId: 'teacher_1',
    teacherName: 'Dr. Sarah Johnson',
    enrolledStudents: [
      'student_1',
      'student_2',
      'student_3',
      'student_4',
      'student_5',
    ],
    isPublished: true,
    createdAt: DateTime(2025, 8, 1),
  ),
  Exam(
    id: 'exam_2',
    title: 'Physics Unit Test',
    subject: 'Physics',
    examType: 'Unit Test',
    examDate: DateTime(2025, 8, 30),
    startTime: '2:00 PM',
    endTime: '3:30 PM',
    duration: 90,
    room: '203',
    syllabus: 'Mechanics, Thermodynamics',
    maxMarks: 50,
    instructions: 'MCQ and short answer questions.',
    teacherId: 'teacher_2',
    teacherName: 'Prof. Michael Brown',
    enrolledStudents: ['student_1', 'student_2', 'student_3'],
    isPublished: true,
    createdAt: DateTime(2025, 8, 5),
  ),
  Exam(
    id: 'exam_3',
    title: 'Chemistry Practical Exam',
    subject: 'Chemistry',
    examType: 'Practical Exam',
    examDate: DateTime(2025, 9, 2),
    startTime: '9:00 AM',
    endTime: '12:00 PM',
    duration: 180,
    room: 'Lab-A',
    syllabus: 'Organic Chemistry Lab Work',
    maxMarks: 50,
    instructions: 'Practical examination with lab work and analysis.',
    teacherId: 'teacher_3',
    teacherName: 'Dr. Emily Davis',
    enrolledStudents: ['student_2', 'student_3', 'student_4', 'student_5'],
    isPublished: true,
    createdAt: DateTime(2025, 8, 10),
  ),
  Exam(
    id: 'exam_4',
    title: 'Computer Science Final Exam',
    subject: 'Computer Science',
    examType: 'Final Exam',
    examDate: DateTime(2025, 7, 25),
    startTime: '10:00 AM',
    endTime: '1:00 PM',
    duration: 180,
    room: 'CS-Lab',
    syllabus: 'Data Structures, Algorithms, Programming',
    maxMarks: 100,
    instructions: 'Theory and practical programming questions.',
    teacherId: 'teacher_4',
    teacherName: 'Dr. James Wilson',
    enrolledStudents: ['student_1', 'student_3', 'student_4'],
    isPublished: true,
    createdAt: DateTime(2025, 7, 1),
  ),
];

final List<Student> _mockStudents = [
  Student(
    id: 'student_1',
    name: 'Alice Johnson',
    rollNumber: 'CS2023001',
    email: 'alice.johnson@school.edu',
    className: '12th',
    section: 'A',
  ),
  Student(
    id: 'student_2',
    name: 'Bob Smith',
    rollNumber: 'CS2023002',
    email: 'bob.smith@school.edu',
    className: '12th',
    section: 'A',
  ),
  Student(
    id: 'student_3',
    name: 'Carol Davis',
    rollNumber: 'CS2023003',
    email: 'carol.davis@school.edu',
    className: '12th',
    section: 'B',
  ),
  Student(
    id: 'student_4',
    name: 'David Brown',
    rollNumber: 'CS2023004',
    email: 'david.brown@school.edu',
    className: '12th',
    section: 'A',
  ),
  Student(
    id: 'student_5',
    name: 'Eva Wilson',
    rollNumber: 'CS2023005',
    email: 'eva.wilson@school.edu',
    className: '12th',
    section: 'B',
  ),
];

final List<ExamResult> _mockResults = [
  // Computer Science Final Exam Results
  ExamResult(
    id: 'result_1',
    examId: 'exam_4',
    studentId: 'student_1',
    studentName: 'Alice Johnson',
    studentRollNumber: 'CS2023001',
    obtainedMarks: 99,
    maxMarks: 100,
    percentage: 99.0,
    grade: 'A+',
    remarks: 'Exceptional performance across all CS topics.',
    gradedAt: DateTime(2025, 7, 26),
    teacherId: 'teacher_4',
  ),
  ExamResult(
    id: 'result_2',
    examId: 'exam_4',
    studentId: 'student_3',
    studentName: 'Carol Davis',
    studentRollNumber: 'CS2023003',
    obtainedMarks: 92,
    maxMarks: 100,
    percentage: 92.0,
    grade: 'A',
    remarks: 'Strong performance in algorithms and data structures.',
    gradedAt: DateTime(2025, 7, 26),
    teacherId: 'teacher_4',
  ),
  ExamResult(
    id: 'result_3',
    examId: 'exam_4',
    studentId: 'student_4',
    studentName: 'David Brown',
    studentRollNumber: 'CS2023004',
    obtainedMarks: 87,
    maxMarks: 100,
    percentage: 87.0,
    grade: 'A-',
    remarks: 'Good understanding of programming concepts.',
    gradedAt: DateTime(2025, 7, 26),
    teacherId: 'teacher_4',
  ),

  // Mathematics Mid-term (upcoming - will be graded later)
  ExamResult(
    id: 'result_4',
    examId: 'exam_1',
    studentId: 'student_1',
    studentName: 'Alice Johnson',
    studentRollNumber: 'CS2023001',
    obtainedMarks: 0,
    maxMarks: 100,
    percentage: 0,
    grade: '',
    isAbsent: false,
    gradedAt: DateTime(2025, 8, 29), // Future date - not graded yet
    teacherId: 'teacher_1',
  ),
];

// Mock teachers data
final List<Teacher> _mockTeachers = [
  Teacher(
    id: 'teacher_1',
    name: 'Dr. Sarah Johnson',
    email: 'sarah.johnson@school.edu',
    subjects: ['Mathematics', 'Physics'],
    classes: ['12th-A', '12th-B'],
    department: 'Science',
  ),
  Teacher(
    id: 'teacher_2',
    name: 'Prof. Michael Brown',
    email: 'michael.brown@school.edu',
    subjects: ['Physics', 'Chemistry'],
    classes: ['11th-A', '11th-B'],
    department: 'Science',
  ),
  Teacher(
    id: 'teacher_3',
    name: 'Dr. Emily Davis',
    email: 'emily.davis@school.edu',
    subjects: ['Chemistry', 'Biology'],
    classes: ['12th-B', '10th-A'],
    department: 'Science',
  ),
  Teacher(
    id: 'teacher_4',
    name: 'Dr. James Wilson',
    email: 'james.wilson@school.edu',
    subjects: ['Computer Science', 'Mathematics'],
    classes: ['12th-A', '11th-A'],
    department: 'Computer Science',
  ),
];

// Mock classes data
final List<ClassInfo> _mockClasses = [
  ClassInfo(
    id: 'class_1',
    name: '12th',
    section: 'A',
    studentIds: ['student_1', 'student_2', 'student_4'],
    classTeacherId: 'teacher_1',
  ),
  ClassInfo(
    id: 'class_2',
    name: '12th',
    section: 'B',
    studentIds: ['student_3', 'student_5'],
    classTeacherId: 'teacher_2',
  ),
  ClassInfo(
    id: 'class_3',
    name: '11th',
    section: 'A',
    studentIds: ['student_1', 'student_3'],
    classTeacherId: 'teacher_3',
  ),
];
