enum AttendanceStatus { present, absent, leave }

class Student {
  final String id;
  final String name;
  final String rollNumber;
  final String classId;
  final String? avatar;
  final String? parentContact;

  const Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.classId,
    this.avatar,
    this.parentContact,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      name: json['name'] as String,
      rollNumber: json['rollNumber'] as String,
      classId: json['classId'] as String,
      avatar: json['avatar'] as String?,
      parentContact: json['parentContact'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rollNumber': rollNumber,
      'classId': classId,
      'avatar': avatar,
      'parentContact': parentContact,
    };
  }
}

class SchoolClass {
  final String id;
  final String name;
  final String section;
  final String subject;
  final String teacherId;
  final String timeSlot;
  final List<Student> students;

  const SchoolClass({
    required this.id,
    required this.name,
    required this.section,
    required this.subject,
    required this.teacherId,
    required this.timeSlot,
    required this.students,
  });

  String get displayName => '$name-$section ($subject)';

  factory SchoolClass.fromJson(Map<String, dynamic> json) {
    return SchoolClass(
      id: json['id'] as String,
      name: json['name'] as String,
      section: json['section'] as String,
      subject: json['subject'] as String,
      teacherId: json['teacherId'] as String,
      timeSlot: json['timeSlot'] as String,
      students: (json['students'] as List<dynamic>)
          .map((student) => Student.fromJson(student as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'section': section,
      'subject': subject,
      'teacherId': teacherId,
      'timeSlot': timeSlot,
      'students': students.map((student) => student.toJson()).toList(),
    };
  }
}

class AttendanceRecord {
  final String id;
  final String studentId;
  final String classId;
  final String teacherId;
  final DateTime date;
  final AttendanceStatus status;
  final String? reason;
  final DateTime createdAt;

  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.classId,
    required this.teacherId,
    required this.date,
    required this.status,
    this.reason,
    required this.createdAt,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      classId: json['classId'] as String,
      teacherId: json['teacherId'] as String,
      date: DateTime.parse(json['date'] as String),
      status: AttendanceStatus.values.firstWhere(
        (status) => status.name == json['status'],
      ),
      reason: json['reason'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'classId': classId,
      'teacherId': teacherId,
      'date': date.toIso8601String(),
      'status': status.name,
      'reason': reason,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class AttendanceSession {
  final String classId;
  final String className;
  final String subject;
  final DateTime date;
  final String timeSlot;
  final Map<String, AttendanceRecord> records; // studentId -> AttendanceRecord
  final bool isSubmitted;

  const AttendanceSession({
    required this.classId,
    required this.className,
    required this.subject,
    required this.date,
    required this.timeSlot,
    required this.records,
    this.isSubmitted = false,
  });

  factory AttendanceSession.fromClass(SchoolClass schoolClass, DateTime date) {
    return AttendanceSession(
      classId: schoolClass.id,
      className: schoolClass.displayName,
      subject: schoolClass.subject,
      date: date,
      timeSlot: schoolClass.timeSlot,
      records: {},
    );
  }

  AttendanceSession copyWith({
    String? classId,
    String? className,
    String? subject,
    DateTime? date,
    String? timeSlot,
    Map<String, AttendanceRecord>? records,
    bool? isSubmitted,
  }) {
    return AttendanceSession(
      classId: classId ?? this.classId,
      className: className ?? this.className,
      subject: subject ?? this.subject,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      records: records ?? this.records,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }

  int get presentCount => records.values
      .where((record) => record.status == AttendanceStatus.present)
      .length;

  int get absentCount => records.values
      .where((record) => record.status == AttendanceStatus.absent)
      .length;

  int get leaveCount => records.values
      .where((record) => record.status == AttendanceStatus.leave)
      .length;

  double get attendancePercentage {
    final totalMarked = records.length;
    if (totalMarked == 0) return 0.0;
    return (presentCount / totalMarked) * 100;
  }
}
