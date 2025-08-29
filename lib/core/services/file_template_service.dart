import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../utils/csv_helper.dart';

class FileTemplateService {
  /// Downloads a CSV template for bulk grade upload
  static Future<void> downloadCSVTemplate({
    required BuildContext context,
    required String examTitle,
    required int maxMarks,
    List<Map<String, String>>? studentData,
  }) async {
    try {
      // Generate template content with actual student data if available
      final templateContent = _generateCSVContent(
        examTitle: examTitle,
        maxMarks: maxMarks,
        studentData: studentData,
      );

      // Get the downloads directory
      final directory = await _getDownloadsDirectory();

      // Create filename with timestamp
      final timestamp = DateTime.now().toIso8601String().split('T')[0];
      final fileName =
          'bulk_grades_template_${examTitle.replaceAll(' ', '_')}_$timestamp.csv';

      // Create the file
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(templateContent);

      // Show success dialog with options
      if (context.mounted) {
        _showDownloadSuccessDialog(
          context: context,
          fileName: fileName,
          filePath: file.path,
        );
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorSnackBar(
          context,
          'Failed to download CSV template: ${e.toString()}',
        );
      }
    }
  }

  /// Downloads an Excel template for bulk grade upload (future implementation)
  static Future<void> downloadExcelTemplate({
    required BuildContext context,
    required String examTitle,
    required int maxMarks,
    List<Map<String, String>>? studentData,
  }) async {
    // For now, create an Excel-compatible CSV
    try {
      final templateContent = _generateExcelCompatibleCSV(
        examTitle: examTitle,
        maxMarks: maxMarks,
        studentData: studentData,
      );

      final directory = await _getDownloadsDirectory();
      final timestamp = DateTime.now().toIso8601String().split('T')[0];
      final fileName =
          'bulk_grades_template_${examTitle.replaceAll(' ', '_')}_$timestamp.xlsx';

      final file = File('${directory.path}/$fileName');
      await file.writeAsString(templateContent);

      if (context.mounted) {
        _showDownloadSuccessDialog(
          context: context,
          fileName: fileName,
          filePath: file.path,
          isExcel: true,
        );
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorSnackBar(
          context,
          'Failed to download Excel template: ${e.toString()}',
        );
      }
    }
  }

  /// Shares a template file via system share dialog
  static Future<void> shareTemplate({
    required String filePath,
    required String fileName,
    String? message,
  }) async {
    try {
      await Share.shareXFiles(
        [XFile(filePath)],
        text: message ?? 'Bulk Grade Upload Template',
        subject: fileName,
      );
    } catch (e) {
      throw Exception('Failed to share template: $e');
    }
  }

  /// Validates uploaded file format and structure
  static Future<Map<String, dynamic>> validateUploadedFile(File file) async {
    final result = {
      'isValid': false,
      'fileType': '',
      'errorMessage': '',
      'preview': <Map<String, dynamic>>[],
    };

    try {
      final fileName = file.path.toLowerCase();

      if (fileName.endsWith('.csv')) {
        result['fileType'] = 'CSV';
        final csvData = await CsvHelper.parseCsvFile(file);

        if (csvData.isEmpty) {
          result['errorMessage'] = 'File is empty';
          return result;
        }

        // Validate structure
        final validation = _validateCSVStructure(csvData);
        result['isValid'] = validation['isValid'];
        result['errorMessage'] = validation['errorMessage'];
        result['preview'] = validation['preview'];
      } else if (fileName.endsWith('.xlsx') || fileName.endsWith('.xls')) {
        result['fileType'] = 'Excel';
        // For now, show message that Excel parsing needs implementation
        result['errorMessage'] =
            'Excel files not yet supported. Please convert to CSV format.';
      } else {
        result['errorMessage'] =
            'Unsupported file format. Please use CSV or Excel files.';
      }
    } catch (e) {
      result['errorMessage'] = 'Error reading file: ${e.toString()}';
    }

    return result;
  }

  /// Gets the appropriate downloads directory for the platform
  static Future<Directory> _getDownloadsDirectory() async {
    if (Platform.isAndroid) {
      // Try to get the Downloads directory
      final directory = Directory('/storage/emulated/0/Download');
      if (await directory.exists()) {
        return directory;
      }
    }

    // Fallback to documents directory
    return await getApplicationDocumentsDirectory();
  }

  /// Generates CSV content with proper formatting
  static String _generateCSVContent({
    required String examTitle,
    required int maxMarks,
    List<Map<String, String>>? studentData,
  }) {
    final buffer = StringBuffer();

    // Add metadata
    buffer.writeln('# Bulk Grade Upload Template');
    buffer.writeln('# Exam: $examTitle');
    buffer.writeln('# Maximum Marks: $maxMarks');
    buffer.writeln('# Generated: ${DateTime.now().toString()}');
    buffer.writeln('# Instructions:');
    buffer.writeln('# 1. Fill in the Obtained Marks column');
    buffer.writeln('# 2. Grade will be auto-calculated (leave blank)');
    buffer.writeln('# 3. Save and upload this file');
    buffer.writeln('#');

    // Add headers
    buffer.writeln('Roll Number,Student Name,Obtained Marks,Grade');

    // Add student data or sample data
    if (studentData != null && studentData.isNotEmpty) {
      for (final student in studentData) {
        buffer.writeln('${student['rollNumber']},${student['name']},,');
      }
    } else {
      // Sample data
      buffer.writeln('2021001,John Doe,,');
      buffer.writeln('2021002,Jane Smith,,');
      buffer.writeln('2021003,Bob Wilson,,');
      buffer.writeln('2021004,Alice Johnson,,');
      buffer.writeln('2021005,Charlie Brown,,');
    }

    return buffer.toString();
  }

  /// Generates Excel-compatible CSV
  static String _generateExcelCompatibleCSV({
    required String examTitle,
    required int maxMarks,
    List<Map<String, String>>? studentData,
  }) {
    // Excel-compatible CSV with UTF-8 BOM
    final csvContent = _generateCSVContent(
      examTitle: examTitle,
      maxMarks: maxMarks,
      studentData: studentData,
    );

    // Add BOM for Excel compatibility
    return '\uFEFF$csvContent';
  }

  /// Validates CSV file structure
  static Map<String, dynamic> _validateCSVStructure(
    List<List<String>> csvData,
  ) {
    final result = {
      'isValid': false,
      'errorMessage': '',
      'preview': <Map<String, dynamic>>[],
    };

    if (csvData.isEmpty) {
      result['errorMessage'] = 'File is empty';
      return result;
    }

    // Skip comment lines and find header
    int headerIndex = -1;
    List<String> headers = [];

    for (int i = 0; i < csvData.length; i++) {
      final row = csvData[i];
      if (row.isNotEmpty && !row[0].startsWith('#')) {
        headers = row.map((cell) => cell.trim().toLowerCase()).toList();
        headerIndex = i;
        break;
      }
    }

    if (headerIndex == -1) {
      result['errorMessage'] = 'No valid header row found';
      return result;
    }

    // Validate required columns
    final requiredColumns = ['roll number', 'obtained marks'];
    final missingColumns = <String>[];

    for (final required in requiredColumns) {
      if (!headers.any((header) => header.contains(required))) {
        missingColumns.add(required);
      }
    }

    if (missingColumns.isNotEmpty) {
      result['errorMessage'] =
          'Missing required columns: ${missingColumns.join(', ')}';
      return result;
    }

    // Create preview data
    final preview = <Map<String, dynamic>>[];
    final dataRows = csvData
        .skip(headerIndex + 1)
        .take(5); // Preview first 5 rows

    for (final row in dataRows) {
      if (row.length >= 2) {
        preview.add({
          'rollNumber': row.isNotEmpty ? row[0] : '',
          'studentName': row.length > 1 ? row[1] : '',
          'marks': row.length > 2 ? row[2] : '',
          'grade': row.length > 3 ? row[3] : '',
        });
      }
    }

    result['isValid'] = true;
    result['preview'] = preview;
    return result;
  }

  /// Shows success dialog with file options
  static void _showDownloadSuccessDialog({
    required BuildContext context,
    required String fileName,
    required String filePath,
    bool isExcel = false,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            const SizedBox(width: 12),
            const Text('Template Downloaded'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('File saved successfully:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                fileName,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (isExcel) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.orange[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This is an Excel-compatible CSV. Open with Excel or Google Sheets.',
                        style: TextStyle(
                          color: Colors.orange[700],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            const Text(
              'Instructions:\n1. Fill in the marks for each student\n2. Save the file\n3. Upload it back using the file picker',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              shareTemplate(filePath: filePath, fileName: fileName);
            },
            icon: const Icon(Icons.share, size: 18),
            label: const Text('Share'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Shows error snackbar
  static void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
