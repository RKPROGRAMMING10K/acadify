import 'package:flutter/foundation.dart';

// Assignment Status Enum
enum AssignmentStatus { draft, published, expired }

// Assignment Priority Enum
enum AssignmentPriority { low, medium, high, urgent }

// Submission Status Enum
enum SubmissionStatus { notSubmitted, submitted, late, graded }

// Subject Model
@immutable
class Subject {
  final String id;
  final String name;
  final String code;
  final String? description;
  final String? color; // Hex color code

  const Subject({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    this.color,
  });

  Subject copyWith({
    String? id,
    String? name,
    String? code,
    String? description,
    String? color,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      description: description ?? this.description,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'description': description,
      'color': color,
    };
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      description: json['description'],
      color: json['color'],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Subject && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Subject(id: $id, name: $name, code: $code)';
}

// Assignment Model
@immutable
class Assignment {
  final String id;
  final String title;
  final String description;
  final String classId;
  final String subjectId;
  final String teacherId;
  final DateTime createdAt;
  final DateTime dueDate;
  final DateTime? publishedAt;
  final AssignmentStatus status;
  final AssignmentPriority priority;
  final int maxMarks;
  final List<String> attachments; // File paths/URLs
  final Map<String, dynamic>? metadata; // Additional data
  final bool allowLateSubmission;
  final int? latePenaltyPercent;

  const Assignment({
    required this.id,
    required this.title,
    required this.description,
    required this.classId,
    required this.subjectId,
    required this.teacherId,
    required this.createdAt,
    required this.dueDate,
    this.publishedAt,
    required this.status,
    required this.priority,
    required this.maxMarks,
    this.attachments = const [],
    this.metadata,
    this.allowLateSubmission = false,
    this.latePenaltyPercent,
  });

  Assignment copyWith({
    String? id,
    String? title,
    String? description,
    String? classId,
    String? subjectId,
    String? teacherId,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? publishedAt,
    AssignmentStatus? status,
    AssignmentPriority? priority,
    int? maxMarks,
    List<String>? attachments,
    Map<String, dynamic>? metadata,
    bool? allowLateSubmission,
    int? latePenaltyPercent,
  }) {
    return Assignment(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      classId: classId ?? this.classId,
      subjectId: subjectId ?? this.subjectId,
      teacherId: teacherId ?? this.teacherId,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      publishedAt: publishedAt ?? this.publishedAt,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      maxMarks: maxMarks ?? this.maxMarks,
      attachments: attachments ?? this.attachments,
      metadata: metadata ?? this.metadata,
      allowLateSubmission: allowLateSubmission ?? this.allowLateSubmission,
      latePenaltyPercent: latePenaltyPercent ?? this.latePenaltyPercent,
    );
  }

  bool get isOverdue => DateTime.now().isAfter(dueDate);
  bool get isPublished => status == AssignmentStatus.published;
  bool get isDraft => status == AssignmentStatus.draft;

  String get priorityText {
    switch (priority) {
      case AssignmentPriority.low:
        return 'Low';
      case AssignmentPriority.medium:
        return 'Medium';
      case AssignmentPriority.high:
        return 'High';
      case AssignmentPriority.urgent:
        return 'Urgent';
    }
  }

  String get statusText {
    switch (status) {
      case AssignmentStatus.draft:
        return 'Draft';
      case AssignmentStatus.published:
        return 'Published';
      case AssignmentStatus.expired:
        return 'Expired';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'classId': classId,
      'subjectId': subjectId,
      'teacherId': teacherId,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'publishedAt': publishedAt?.toIso8601String(),
      'status': status.name,
      'priority': priority.name,
      'maxMarks': maxMarks,
      'attachments': attachments,
      'metadata': metadata,
      'allowLateSubmission': allowLateSubmission,
      'latePenaltyPercent': latePenaltyPercent,
    };
  }

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      classId: json['classId'],
      subjectId: json['subjectId'],
      teacherId: json['teacherId'],
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: DateTime.parse(json['dueDate']),
      publishedAt: json['publishedAt'] != null
          ? DateTime.parse(json['publishedAt'])
          : null,
      status: AssignmentStatus.values.byName(json['status']),
      priority: AssignmentPriority.values.byName(json['priority']),
      maxMarks: json['maxMarks'],
      attachments: List<String>.from(json['attachments'] ?? []),
      metadata: json['metadata'],
      allowLateSubmission: json['allowLateSubmission'] ?? false,
      latePenaltyPercent: json['latePenaltyPercent'],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Assignment && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Assignment(id: $id, title: $title, class: $classId)';
}

// Student Submission Model
@immutable
class AssignmentSubmission {
  final String id;
  final String assignmentId;
  final String studentId;
  final String? content;
  final List<String> attachments; // File paths/URLs
  final DateTime submittedAt;
  final SubmissionStatus status;
  final int? marksObtained;
  final String? feedback;
  final String? gradedBy;
  final DateTime? gradedAt;

  const AssignmentSubmission({
    required this.id,
    required this.assignmentId,
    required this.studentId,
    this.content,
    this.attachments = const [],
    required this.submittedAt,
    required this.status,
    this.marksObtained,
    this.feedback,
    this.gradedBy,
    this.gradedAt,
  });

  AssignmentSubmission copyWith({
    String? id,
    String? assignmentId,
    String? studentId,
    String? content,
    List<String>? attachments,
    DateTime? submittedAt,
    SubmissionStatus? status,
    int? marksObtained,
    String? feedback,
    String? gradedBy,
    DateTime? gradedAt,
  }) {
    return AssignmentSubmission(
      id: id ?? this.id,
      assignmentId: assignmentId ?? this.assignmentId,
      studentId: studentId ?? this.studentId,
      content: content ?? this.content,
      attachments: attachments ?? this.attachments,
      submittedAt: submittedAt ?? this.submittedAt,
      status: status ?? this.status,
      marksObtained: marksObtained ?? this.marksObtained,
      feedback: feedback ?? this.feedback,
      gradedBy: gradedBy ?? this.gradedBy,
      gradedAt: gradedAt ?? this.gradedAt,
    );
  }

  bool get isGraded => status == SubmissionStatus.graded;
  bool get isLate => status == SubmissionStatus.late;

  String get statusText {
    switch (status) {
      case SubmissionStatus.notSubmitted:
        return 'Not Submitted';
      case SubmissionStatus.submitted:
        return 'Submitted';
      case SubmissionStatus.late:
        return 'Late Submission';
      case SubmissionStatus.graded:
        return 'Graded';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'assignmentId': assignmentId,
      'studentId': studentId,
      'content': content,
      'attachments': attachments,
      'submittedAt': submittedAt.toIso8601String(),
      'status': status.name,
      'marksObtained': marksObtained,
      'feedback': feedback,
      'gradedBy': gradedBy,
      'gradedAt': gradedAt?.toIso8601String(),
    };
  }

  factory AssignmentSubmission.fromJson(Map<String, dynamic> json) {
    return AssignmentSubmission(
      id: json['id'],
      assignmentId: json['assignmentId'],
      studentId: json['studentId'],
      content: json['content'],
      attachments: List<String>.from(json['attachments'] ?? []),
      submittedAt: DateTime.parse(json['submittedAt']),
      status: SubmissionStatus.values.byName(json['status']),
      marksObtained: json['marksObtained'],
      feedback: json['feedback'],
      gradedBy: json['gradedBy'],
      gradedAt: json['gradedAt'] != null
          ? DateTime.parse(json['gradedAt'])
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssignmentSubmission &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'AssignmentSubmission(id: $id, student: $studentId)';
}
