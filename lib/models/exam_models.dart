class Exam {
  final String id;
  final String title;
  final String subject;
  final String examType;
  final DateTime examDate;
  final String startTime;
  final String endTime;
  final int duration; // in minutes
  final String room;
  final String syllabus;
  final int maxMarks;
  final String instructions;
  final String teacherId;
  final String teacherName;
  final List<String> enrolledStudents;
  final bool isPublished;
  final DateTime createdAt;

  Exam({
    required this.id,
    required this.title,
    required this.subject,
    required this.examType,
    required this.examDate,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.room,
    required this.syllabus,
    required this.maxMarks,
    required this.instructions,
    required this.teacherId,
    required this.teacherName,
    required this.enrolledStudents,
    this.isPublished = false,
    required this.createdAt,
  });

  Exam copyWith({
    String? id,
    String? title,
    String? subject,
    String? examType,
    DateTime? examDate,
    String? startTime,
    String? endTime,
    int? duration,
    String? room,
    String? syllabus,
    int? maxMarks,
    String? instructions,
    String? teacherId,
    String? teacherName,
    List<String>? enrolledStudents,
    bool? isPublished,
    DateTime? createdAt,
  }) {
    return Exam(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      examType: examType ?? this.examType,
      examDate: examDate ?? this.examDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      room: room ?? this.room,
      syllabus: syllabus ?? this.syllabus,
      maxMarks: maxMarks ?? this.maxMarks,
      instructions: instructions ?? this.instructions,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      enrolledStudents: enrolledStudents ?? this.enrolledStudents,
      isPublished: isPublished ?? this.isPublished,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'examType': examType,
      'examDate': examDate.toIso8601String(),
      'startTime': startTime,
      'endTime': endTime,
      'duration': duration,
      'room': room,
      'syllabus': syllabus,
      'maxMarks': maxMarks,
      'instructions': instructions,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'enrolledStudents': enrolledStudents,
      'isPublished': isPublished,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      subject: json['subject'] ?? '',
      examType: json['examType'] ?? '',
      examDate: DateTime.parse(
        json['examDate'] ?? DateTime.now().toIso8601String(),
      ),
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      duration: json['duration'] ?? 0,
      room: json['room'] ?? '',
      syllabus: json['syllabus'] ?? '',
      maxMarks: json['maxMarks'] ?? 0,
      instructions: json['instructions'] ?? '',
      teacherId: json['teacherId'] ?? '',
      teacherName: json['teacherName'] ?? '',
      enrolledStudents: List<String>.from(json['enrolledStudents'] ?? []),
      isPublished: json['isPublished'] ?? false,
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}

class ExamResult {
  final String id;
  final String examId;
  final String studentId;
  final String studentName;
  final String studentRollNumber;
  final double obtainedMarks;
  final double maxMarks;
  final double percentage;
  final String grade;
  final String? remarks;
  final bool isAbsent;
  final DateTime? submittedAt;
  final DateTime gradedAt;
  final String teacherId;

  ExamResult({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.studentName,
    required this.studentRollNumber,
    required this.obtainedMarks,
    required this.maxMarks,
    required this.percentage,
    required this.grade,
    this.remarks,
    this.isAbsent = false,
    this.submittedAt,
    required this.gradedAt,
    required this.teacherId,
  });

  ExamResult copyWith({
    String? id,
    String? examId,
    String? studentId,
    String? studentName,
    String? studentRollNumber,
    double? obtainedMarks,
    double? maxMarks,
    double? percentage,
    String? grade,
    String? remarks,
    bool? isAbsent,
    DateTime? submittedAt,
    DateTime? gradedAt,
    String? teacherId,
  }) {
    return ExamResult(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentRollNumber: studentRollNumber ?? this.studentRollNumber,
      obtainedMarks: obtainedMarks ?? this.obtainedMarks,
      maxMarks: maxMarks ?? this.maxMarks,
      percentage: percentage ?? this.percentage,
      grade: grade ?? this.grade,
      remarks: remarks ?? this.remarks,
      isAbsent: isAbsent ?? this.isAbsent,
      submittedAt: submittedAt ?? this.submittedAt,
      gradedAt: gradedAt ?? this.gradedAt,
      teacherId: teacherId ?? this.teacherId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'examId': examId,
      'studentId': studentId,
      'studentName': studentName,
      'studentRollNumber': studentRollNumber,
      'obtainedMarks': obtainedMarks,
      'maxMarks': maxMarks,
      'percentage': percentage,
      'grade': grade,
      'remarks': remarks,
      'isAbsent': isAbsent,
      'submittedAt': submittedAt?.toIso8601String(),
      'gradedAt': gradedAt.toIso8601String(),
      'teacherId': teacherId,
    };
  }

  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      id: json['id'] ?? '',
      examId: json['examId'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      studentRollNumber: json['studentRollNumber'] ?? '',
      obtainedMarks: (json['obtainedMarks'] ?? 0).toDouble(),
      maxMarks: (json['maxMarks'] ?? 0).toDouble(),
      percentage: (json['percentage'] ?? 0).toDouble(),
      grade: json['grade'] ?? '',
      remarks: json['remarks'],
      isAbsent: json['isAbsent'] ?? false,
      submittedAt: json['submittedAt'] != null
          ? DateTime.parse(json['submittedAt'])
          : null,
      gradedAt: DateTime.parse(
        json['gradedAt'] ?? DateTime.now().toIso8601String(),
      ),
      teacherId: json['teacherId'] ?? '',
    );
  }
}

class Student {
  final String id;
  final String name;
  final String rollNumber;
  final String email;
  final String className;
  final String section;
  final bool isActive;

  Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.email,
    required this.className,
    required this.section,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rollNumber': rollNumber,
      'email': email,
      'className': className,
      'section': section,
      'isActive': isActive,
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      rollNumber: json['rollNumber'] ?? '',
      email: json['email'] ?? '',
      className: json['className'] ?? '',
      section: json['section'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }
}

class ExamStatistics {
  final String examId;
  final int totalStudents;
  final int presentStudents;
  final int absentStudents;
  final double averageMarks;
  final double highestMarks;
  final double lowestMarks;
  final Map<String, int> gradeDistribution;
  final double passPercentage;

  ExamStatistics({
    required this.examId,
    required this.totalStudents,
    required this.presentStudents,
    required this.absentStudents,
    required this.averageMarks,
    required this.highestMarks,
    required this.lowestMarks,
    required this.gradeDistribution,
    required this.passPercentage,
  });

  Map<String, dynamic> toJson() {
    return {
      'examId': examId,
      'totalStudents': totalStudents,
      'presentStudents': presentStudents,
      'absentStudents': absentStudents,
      'averageMarks': averageMarks,
      'highestMarks': highestMarks,
      'lowestMarks': lowestMarks,
      'gradeDistribution': gradeDistribution,
      'passPercentage': passPercentage,
    };
  }

  factory ExamStatistics.fromJson(Map<String, dynamic> json) {
    return ExamStatistics(
      examId: json['examId'] ?? '',
      totalStudents: json['totalStudents'] ?? 0,
      presentStudents: json['presentStudents'] ?? 0,
      absentStudents: json['absentStudents'] ?? 0,
      averageMarks: (json['averageMarks'] ?? 0).toDouble(),
      highestMarks: (json['highestMarks'] ?? 0).toDouble(),
      lowestMarks: (json['lowestMarks'] ?? 0).toDouble(),
      gradeDistribution: Map<String, int>.from(json['gradeDistribution'] ?? {}),
      passPercentage: (json['passPercentage'] ?? 0).toDouble(),
    );
  }
}

enum ExamType {
  classTest,
  unitTest,
  midTerm,
  endTerm,
  quiz,
  practicalExam,
  assignment,
  project,
}

extension ExamTypeExtension on ExamType {
  String get displayName {
    switch (this) {
      case ExamType.classTest:
        return 'Class Test';
      case ExamType.unitTest:
        return 'Unit Test';
      case ExamType.midTerm:
        return 'Mid-term Exam';
      case ExamType.endTerm:
        return 'End-term Exam';
      case ExamType.quiz:
        return 'Quiz';
      case ExamType.practicalExam:
        return 'Practical Exam';
      case ExamType.assignment:
        return 'Assignment';
      case ExamType.project:
        return 'Project';
    }
  }

  static ExamType fromString(String value) {
    return ExamType.values.firstWhere(
      (type) => type.displayName.toLowerCase() == value.toLowerCase(),
      orElse: () => ExamType.classTest,
    );
  }
}

// Enhanced Teacher model for subject management
class Teacher {
  final String id;
  final String name;
  final String email;
  final List<String> subjects;
  final List<String> classes;
  final String department;
  final bool isActive;

  Teacher({
    required this.id,
    required this.name,
    required this.email,
    required this.subjects,
    required this.classes,
    required this.department,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'subjects': subjects,
      'classes': classes,
      'department': department,
      'isActive': isActive,
    };
  }

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      subjects: List<String>.from(json['subjects'] ?? []),
      classes: List<String>.from(json['classes'] ?? []),
      department: json['department'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }
}

// Enhanced Class model
class ClassInfo {
  final String id;
  final String name;
  final String section;
  final List<String> studentIds;
  final String classTeacherId;

  ClassInfo({
    required this.id,
    required this.name,
    required this.section,
    required this.studentIds,
    required this.classTeacherId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'section': section,
      'studentIds': studentIds,
      'classTeacherId': classTeacherId,
    };
  }

  factory ClassInfo.fromJson(Map<String, dynamic> json) {
    return ClassInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      section: json['section'] ?? '',
      studentIds: List<String>.from(json['studentIds'] ?? []),
      classTeacherId: json['classTeacherId'] ?? '',
    );
  }
}

class GradeScale {
  static const Map<String, double> standardScale = {
    'A+': 95,
    'A': 90,
    'A-': 85,
    'B+': 80,
    'B': 75,
    'B-': 70,
    'C+': 65,
    'C': 60,
    'C-': 55,
    'D': 50,
    'F': 0,
  };

  static String calculateGrade(double percentage) {
    for (final entry in standardScale.entries) {
      if (percentage >= entry.value) {
        return entry.key;
      }
    }
    return 'F';
  }

  static bool isPassing(String grade) {
    return grade != 'F';
  }
}
