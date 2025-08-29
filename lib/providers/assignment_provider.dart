import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/assignment_models.dart';

// Sample subjects data
final subjectsProvider = Provider<List<Subject>>((ref) {
  return [
    const Subject(
      id: 'sub1',
      name: 'Mathematics',
      code: 'MATH',
      description: 'Core Mathematics curriculum',
      color: '#2196F3',
    ),
    const Subject(
      id: 'sub2',
      name: 'English Language',
      code: 'ENG',
      description: 'English Language and Literature',
      color: '#4CAF50',
    ),
    const Subject(
      id: 'sub3',
      name: 'Science',
      code: 'SCI',
      description: 'General Science',
      color: '#FF9800',
    ),
    const Subject(
      id: 'sub4',
      name: 'Social Studies',
      code: 'SST',
      description: 'Social Studies and History',
      color: '#9C27B0',
    ),
    const Subject(
      id: 'sub5',
      name: 'Hindi',
      code: 'HIN',
      description: 'Hindi Language',
      color: '#F44336',
    ),
    const Subject(
      id: 'sub6',
      name: 'Computer Science',
      code: 'CS',
      description: 'Computer Science and Programming',
      color: '#607D8B',
    ),
  ];
});

// Assignments provider
final assignmentsProvider =
    StateNotifierProvider<AssignmentsNotifier, List<Assignment>>((ref) {
      return AssignmentsNotifier();
    });

class AssignmentsNotifier extends StateNotifier<List<Assignment>> {
  AssignmentsNotifier() : super(_generateSampleAssignments());

  static List<Assignment> _generateSampleAssignments() {
    final now = DateTime.now();
    return [
      Assignment(
        id: 'assign1',
        title: 'Algebra - Linear Equations',
        description:
            'Solve the given linear equations and show your working. Include step-by-step solutions for all problems.',
        classId: '1',
        subjectId: 'sub1',
        teacherId: 'teacher1',
        createdAt: now.subtract(const Duration(days: 2)),
        dueDate: now.add(const Duration(days: 3)),
        publishedAt: now.subtract(const Duration(days: 1)),
        status: AssignmentStatus.published,
        priority: AssignmentPriority.high,
        maxMarks: 50,
        allowLateSubmission: true,
        latePenaltyPercent: 10,
      ),
      Assignment(
        id: 'assign2',
        title: 'Essay Writing - My School',
        description:
            'Write a descriptive essay about your school in 500 words. Focus on the facilities, teachers, and your experiences.',
        classId: '1',
        subjectId: 'sub2',
        teacherId: 'teacher1',
        createdAt: now.subtract(const Duration(days: 5)),
        dueDate: now.add(const Duration(days: 7)),
        publishedAt: now.subtract(const Duration(days: 4)),
        status: AssignmentStatus.published,
        priority: AssignmentPriority.medium,
        maxMarks: 25,
        allowLateSubmission: false,
      ),
      Assignment(
        id: 'assign3',
        title: 'Science Project - Solar System',
        description:
            'Create a model or presentation about the solar system. Include information about all planets and their characteristics.',
        classId: '2',
        subjectId: 'sub3',
        teacherId: 'teacher1',
        createdAt: now.subtract(const Duration(hours: 6)),
        dueDate: now.add(const Duration(days: 14)),
        status: AssignmentStatus.draft,
        priority: AssignmentPriority.low,
        maxMarks: 100,
        allowLateSubmission: true,
        latePenaltyPercent: 5,
      ),
      Assignment(
        id: 'assign4',
        title: 'History Timeline - Independence Movement',
        description:
            'Create a detailed timeline of India\'s independence movement from 1857 to 1947.',
        classId: '3',
        subjectId: 'sub4',
        teacherId: 'teacher1',
        createdAt: now.subtract(const Duration(days: 1)),
        dueDate: now.add(const Duration(days: 5)),
        publishedAt: now.subtract(const Duration(hours: 12)),
        status: AssignmentStatus.published,
        priority: AssignmentPriority.urgent,
        maxMarks: 75,
        allowLateSubmission: false,
      ),
    ];
  }

  void addAssignment(Assignment assignment) {
    state = [...state, assignment];
  }

  void updateAssignment(Assignment updatedAssignment) {
    state = state.map((assignment) {
      return assignment.id == updatedAssignment.id
          ? updatedAssignment
          : assignment;
    }).toList();
  }

  void deleteAssignment(String assignmentId) {
    state = state.where((assignment) => assignment.id != assignmentId).toList();
  }

  void publishAssignment(String assignmentId) {
    state = state.map((assignment) {
      return assignment.id == assignmentId
          ? assignment.copyWith(
              status: AssignmentStatus.published,
              publishedAt: DateTime.now(),
            )
          : assignment;
    }).toList();
  }

  List<Assignment> getAssignmentsByClass(String classId) {
    return state.where((assignment) => assignment.classId == classId).toList();
  }

  List<Assignment> getAssignmentsBySubject(String subjectId) {
    return state
        .where((assignment) => assignment.subjectId == subjectId)
        .toList();
  }

  List<Assignment> getPublishedAssignments() {
    return state.where((assignment) => assignment.isPublished).toList();
  }

  List<Assignment> getDraftAssignments() {
    return state.where((assignment) => assignment.isDraft).toList();
  }

  List<Assignment> getOverdueAssignments() {
    return state
        .where((assignment) => assignment.isOverdue && assignment.isPublished)
        .toList();
  }
}

// Assignment submissions provider
final assignmentSubmissionsProvider =
    StateNotifierProvider<
      AssignmentSubmissionsNotifier,
      List<AssignmentSubmission>
    >((ref) {
      return AssignmentSubmissionsNotifier();
    });

class AssignmentSubmissionsNotifier
    extends StateNotifier<List<AssignmentSubmission>> {
  AssignmentSubmissionsNotifier() : super(_generateSampleSubmissions());

  static List<AssignmentSubmission> _generateSampleSubmissions() {
    final now = DateTime.now();
    return [
      AssignmentSubmission(
        id: 'sub1',
        assignmentId: 'assign1',
        studentId: '1',
        content:
            'I have solved all the linear equations with step-by-step solutions.',
        attachments: ['math_solutions.pdf'],
        submittedAt: now.subtract(const Duration(hours: 2)),
        status: SubmissionStatus.submitted,
      ),
      AssignmentSubmission(
        id: 'sub2',
        assignmentId: 'assign1',
        studentId: '2',
        content: 'Here are my solutions for the algebra problems.',
        attachments: ['algebra_homework.jpg'],
        submittedAt: now.subtract(const Duration(days: 1)),
        status: SubmissionStatus.graded,
        marksObtained: 45,
        feedback: 'Excellent work! Very clear explanations.',
        gradedBy: 'teacher1',
        gradedAt: now.subtract(const Duration(hours: 6)),
      ),
      AssignmentSubmission(
        id: 'sub3',
        assignmentId: 'assign2',
        studentId: '3',
        content: 'My essay about our wonderful school.',
        attachments: ['school_essay.docx'],
        submittedAt: now.add(const Duration(hours: 2)), // Late submission
        status: SubmissionStatus.late,
      ),
      AssignmentSubmission(
        id: 'sub4',
        assignmentId: 'assign4',
        studentId: '4',
        content: 'Timeline of India\'s freedom struggle with key events.',
        attachments: ['independence_timeline.pdf', 'timeline_chart.png'],
        submittedAt: now.subtract(const Duration(hours: 8)),
        status: SubmissionStatus.submitted,
      ),
    ];
  }

  void addSubmission(AssignmentSubmission submission) {
    state = [...state, submission];
  }

  void updateSubmission(AssignmentSubmission updatedSubmission) {
    state = state.map((submission) {
      return submission.id == updatedSubmission.id
          ? updatedSubmission
          : submission;
    }).toList();
  }

  void gradeSubmission(
    String submissionId,
    int marks,
    String feedback,
    String gradedBy,
  ) {
    state = state.map((submission) {
      return submission.id == submissionId
          ? submission.copyWith(
              marksObtained: marks,
              feedback: feedback,
              gradedBy: gradedBy,
              gradedAt: DateTime.now(),
              status: SubmissionStatus.graded,
            )
          : submission;
    }).toList();
  }

  List<AssignmentSubmission> getSubmissionsForAssignment(String assignmentId) {
    return state
        .where((submission) => submission.assignmentId == assignmentId)
        .toList();
  }

  List<AssignmentSubmission> getSubmissionsByStudent(String studentId) {
    return state
        .where((submission) => submission.studentId == studentId)
        .toList();
  }

  List<AssignmentSubmission> getPendingSubmissions() {
    return state
        .where(
          (submission) =>
              submission.status == SubmissionStatus.submitted ||
              submission.status == SubmissionStatus.late,
        )
        .toList();
  }

  AssignmentSubmission? getSubmission(String assignmentId, String studentId) {
    try {
      return state.firstWhere(
        (submission) =>
            submission.assignmentId == assignmentId &&
            submission.studentId == studentId,
      );
    } catch (e) {
      return null;
    }
  }
}

// Provider to get assignments for a specific class
final classAssignmentsProvider = Provider.family<List<Assignment>, String>((
  ref,
  classId,
) {
  final assignments = ref.watch(assignmentsProvider);
  return assignments
      .where((assignment) => assignment.classId == classId)
      .toList();
});

// Provider to get submissions for a specific assignment
final assignmentSubmissionsForAssignmentProvider =
    Provider.family<List<AssignmentSubmission>, String>((ref, assignmentId) {
      final submissions = ref.watch(assignmentSubmissionsProvider);
      return submissions
          .where((submission) => submission.assignmentId == assignmentId)
          .toList();
    });

// Provider for assignment statistics
final assignmentStatsProvider = Provider<Map<String, int>>((ref) {
  final assignments = ref.watch(assignmentsProvider);
  final submissions = ref.watch(assignmentSubmissionsProvider);

  return {
    'totalAssignments': assignments.length,
    'publishedAssignments': assignments.where((a) => a.isPublished).length,
    'draftAssignments': assignments.where((a) => a.isDraft).length,
    'overdueAssignments': assignments
        .where((a) => a.isOverdue && a.isPublished)
        .length,
    'totalSubmissions': submissions.length,
    'pendingGrading': submissions
        .where(
          (s) =>
              s.status == SubmissionStatus.submitted ||
              s.status == SubmissionStatus.late,
        )
        .length,
    'gradedSubmissions': submissions.where((s) => s.isGraded).length,
  };
});
