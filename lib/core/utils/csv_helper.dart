import 'dart:io';

class CsvHelper {
  static Future<List<List<String>>> parseCsvFile(File file) async {
    try {
      final content = await file.readAsString();
      return parseCsvContent(content);
    } catch (e) {
      throw Exception('Error reading CSV file: $e');
    }
  }

  static List<List<String>> parseCsvContent(String content) {
    final lines = content.split('\n');
    final result = <List<String>>[];

    for (final line in lines) {
      if (line.trim().isNotEmpty) {
        result.add(parseCsvLine(line));
      }
    }

    return result;
  }

  static List<String> parseCsvLine(String line) {
    final result = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final char = line[i];

      if (char == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++; // Skip the next quote
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char == ',' && !inQuotes) {
        result.add(buffer.toString().trim());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }

    result.add(buffer.toString().trim());
    return result;
  }

  static String generateCsvTemplate({
    required List<String> headers,
    List<List<String>>? sampleData,
  }) {
    final buffer = StringBuffer();

    // Add headers
    buffer.writeln(headers.join(','));

    // Add sample data if provided
    if (sampleData != null) {
      for (final row in sampleData) {
        buffer.writeln(row.join(','));
      }
    }

    return buffer.toString();
  }

  static String generateGradesCsvTemplate({
    required String examTitle,
    required int maxMarks,
  }) {
    final headers = ['Roll Number', 'Student Name', 'Obtained Marks', 'Grade'];
    final sampleData = [
      ['2021001', 'John Doe', '85', 'A'],
      ['2021002', 'Jane Smith', '92', 'A+'],
      ['2021003', 'Bob Wilson', '78', 'B+'],
      ['2021004', 'Alice Johnson', '88', 'A'],
    ];

    return generateCsvTemplate(headers: headers, sampleData: sampleData);
  }

  static Map<String, dynamic> validateGradeRow(
    List<String> row,
    int maxMarks,
    List<String> validStudentIds,
  ) {
    final result = <String, dynamic>{
      'isValid': true,
      'errors': <String>[],
      'rollNumber': '',
      'studentName': '',
      'marks': 0,
      'grade': '',
    };

    if (row.length < 3) {
      result['isValid'] = false;
      result['errors'].add('Insufficient data columns');
      return result;
    }

    // Validate roll number
    final rollNumber = row[0].trim();
    if (rollNumber.isEmpty) {
      result['isValid'] = false;
      result['errors'].add('Roll number is required');
    } else {
      result['rollNumber'] = rollNumber;
    }

    // Student name (optional)
    result['studentName'] = row.length > 1 ? row[1].trim() : '';

    // Validate marks
    final marksStr = row[2].trim();
    if (marksStr.isEmpty) {
      result['isValid'] = false;
      result['errors'].add('Marks are required');
    } else {
      try {
        final marks = double.parse(marksStr);
        if (marks < 0) {
          result['isValid'] = false;
          result['errors'].add('Marks cannot be negative');
        } else if (marks > maxMarks) {
          result['isValid'] = false;
          result['errors'].add('Marks exceed maximum ($maxMarks)');
        } else {
          result['marks'] = marks;
          result['grade'] = calculateGrade(marks, maxMarks);
        }
      } catch (e) {
        result['isValid'] = false;
        result['errors'].add('Invalid marks format');
      }
    }

    // Grade (optional - will be calculated if not provided)
    if (row.length > 3 && row[3].trim().isNotEmpty) {
      result['grade'] = row[3].trim();
    }

    return result;
  }

  static String calculateGrade(double marks, int maxMarks) {
    final percentage = (marks / maxMarks) * 100;

    if (percentage >= 90) return 'A+';
    if (percentage >= 80) return 'A';
    if (percentage >= 70) return 'B+';
    if (percentage >= 60) return 'B';
    if (percentage >= 50) return 'C+';
    if (percentage >= 40) return 'C';
    if (percentage >= 30) return 'D';
    return 'F';
  }

  static Future<void> exportGradesToCsv({
    required List<Map<String, dynamic>> grades,
    required String fileName,
    required String examTitle,
  }) async {
    final headers = [
      'Roll Number',
      'Student Name',
      'Obtained Marks',
      'Max Marks',
      'Percentage',
      'Grade',
    ];
    final buffer = StringBuffer();

    // Add title and headers
    buffer.writeln('Exam: $examTitle');
    buffer.writeln('Generated: ${DateTime.now().toString()}');
    buffer.writeln();
    buffer.writeln(headers.join(','));

    // Add grade data
    for (final grade in grades) {
      final row = [
        grade['rollNumber'] ?? '',
        grade['studentName'] ?? '',
        grade['obtainedMarks']?.toString() ?? '',
        grade['maxMarks']?.toString() ?? '',
        '${grade['percentage']?.toStringAsFixed(2) ?? ''}%',
        grade['grade'] ?? '',
      ];
      buffer.writeln(row.join(','));
    }

    // In a real app, you would save this to a file or provide download
    // For now, we'll just simulate the export
    print('Exported CSV content:\n${buffer.toString()}');
  }
}

// Excel helper extensions for future implementation
class ExcelHelper {
  static Future<List<List<String>>> parseExcelFile(File file) async {
    // This would require a package like 'excel' or 'spreadsheet_decoder'
    // For now, we'll throw an exception to indicate it's not implemented
    throw UnimplementedError(
      'Excel parsing not yet implemented. Please install excel parsing package.',
    );
  }

  static Future<void> exportGradesToExcel({
    required List<Map<String, dynamic>> grades,
    required String fileName,
    required String examTitle,
  }) async {
    // This would create an actual Excel file
    throw UnimplementedError(
      'Excel export not yet implemented. Please install excel creation package.',
    );
  }
}
