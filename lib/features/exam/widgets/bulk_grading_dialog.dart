import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../core/theme.dart';
import '../../../models/exam_models.dart';
import '../../../providers/exam_providers.dart';
import '../../../core/utils/csv_helper.dart';
import '../../../core/services/file_template_service.dart';

class BulkGradingDialog extends ConsumerStatefulWidget {
  final Exam exam;

  const BulkGradingDialog({super.key, required this.exam});

  @override
  ConsumerState<BulkGradingDialog> createState() => _BulkGradingDialogState();
}

class _BulkGradingDialogState extends ConsumerState<BulkGradingDialog>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _scaleController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  File? _selectedFile;
  String? _fileName;
  bool _isUploading = false;
  bool _isProcessing = false;
  List<Map<String, dynamic>> _previewData = [];
  List<String> _validationErrors = [];
  int _currentStep = 0; // 0: Upload, 1: Preview, 2: Confirm

  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _fadeController.forward();
    _slideController.forward();
    _scaleController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              height: MediaQuery.of(context).size.height * 0.85,
              constraints: const BoxConstraints(maxWidth: 600, maxHeight: 800),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          Colors.grey[900]!.withOpacity(0.95),
                          Colors.grey[800]!.withOpacity(0.90),
                          Colors.grey[850]!.withOpacity(0.95),
                        ]
                      : [
                          Colors.white.withOpacity(0.95),
                          Colors.grey[50]!.withOpacity(0.90),
                          Colors.white.withOpacity(0.95),
                        ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Column(
                  children: [
                    _buildGlassHeader(theme, isDark),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: _buildStepContent(theme, isDark),
                      ),
                    ),
                    _buildGlassActions(theme, isDark),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassHeader(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.info.withOpacity(0.15),
            AppColors.primary.withOpacity(0.10),
            AppColors.info.withOpacity(0.05),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        border: Border(
          bottom: BorderSide(
            color: AppColors.primary.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 1200),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.info,
                        AppColors.info.withOpacity(0.8),
                        AppColors.primary.withOpacity(0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.info.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.batch_prediction,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [AppColors.info, AppColors.primary],
                  ).createShader(bounds),
                  child: Text(
                    'Bulk Grade Upload',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Upload grades from CSV or Excel files',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white70),
              style: IconButton.styleFrom(backgroundColor: Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent(ThemeData theme, bool isDark) {
    switch (_currentStep) {
      case 0:
        return _buildUploadStep(theme, isDark);
      case 1:
        return _buildPreviewStep(theme, isDark);
      case 2:
        return _buildConfirmStep(theme, isDark);
      default:
        return _buildUploadStep(theme, isDark);
    }
  }

  Widget _buildUploadStep(ThemeData theme, bool isDark) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Indicator
          _buildStepIndicator(theme, isDark),
          const SizedBox(height: 32),

          // Instructions Card
          _buildInstructionsCard(theme, isDark),
          const SizedBox(height: 24),

          // File Upload Section
          _buildFileUploadSection(theme, isDark),
          const SizedBox(height: 24),

          // Template Download
          _buildTemplateSection(theme, isDark),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.grey[800]!.withOpacity(0.8),
                  Colors.grey[900]!.withOpacity(0.6),
                ]
              : [
                  Colors.white.withOpacity(0.8),
                  Colors.grey[50]!.withOpacity(0.6),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.info.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.info.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildStepCircle(0, 'Upload', _currentStep >= 0, theme),
          Expanded(child: _buildStepLine(_currentStep >= 1, theme)),
          _buildStepCircle(1, 'Preview', _currentStep >= 1, theme),
          Expanded(child: _buildStepLine(_currentStep >= 2, theme)),
          _buildStepCircle(2, 'Confirm', _currentStep >= 2, theme),
        ],
      ),
    );
  }

  Widget _buildStepCircle(
    int step,
    String label,
    bool isActive,
    ThemeData theme,
  ) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: isActive
                ? LinearGradient(colors: [AppColors.info, AppColors.primary])
                : null,
            color: isActive ? null : Colors.grey[300],
            borderRadius: BorderRadius.circular(20),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.info.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isActive ? AppColors.info : Colors.grey[500],
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool isActive, ThemeData theme) {
    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        gradient: isActive
            ? LinearGradient(colors: [AppColors.info, AppColors.primary])
            : null,
        color: isActive ? null : Colors.grey[300],
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }

  Widget _buildInstructionsCard(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.warning.withOpacity(0.1),
            AppColors.warning.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.warning, size: 24),
              const SizedBox(width: 12),
              Text(
                'Instructions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Your file should contain the following columns:',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...[
            '• Student ID or Roll Number',
            '• Student Name (optional)',
            '• Obtained Marks',
            '• Grade (optional - will be auto-calculated)',
          ].map(
            (instruction) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                instruction,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileUploadSection(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _selectedFile != null
              ? [
                  AppColors.success.withOpacity(0.1),
                  AppColors.success.withOpacity(0.05),
                ]
              : isDark
              ? [
                  Colors.grey[800]!.withOpacity(0.6),
                  Colors.grey[900]!.withOpacity(0.4),
                ]
              : [
                  Colors.grey[50]!.withOpacity(0.8),
                  Colors.white.withOpacity(0.6),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _selectedFile != null
              ? AppColors.success.withOpacity(0.4)
              : Colors.grey.withOpacity(0.3),
          width: 2,
          style: BorderStyle.solid,
        ),
        boxShadow: [
          BoxShadow(
            color: _selectedFile != null
                ? AppColors.success.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 800),
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Transform.scale(
                scale: 0.8 + (0.2 * value),
                child: Icon(
                  _selectedFile != null
                      ? Icons.check_circle_outline
                      : Icons.cloud_upload_outlined,
                  size: 64,
                  color: _selectedFile != null
                      ? AppColors.success
                      : Colors.grey[400],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          if (_selectedFile != null) ...[
            Text(
              _fileName ?? 'Selected file',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${(_selectedFile!.lengthSync() / 1024).toStringAsFixed(1)} KB',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ] else ...[
            Text(
              'Select CSV or Excel File',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Maximum file size: 5MB\nSupported formats: .csv, .xlsx, .xls',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],

          const SizedBox(height: 24),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.info, AppColors.primary],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.info.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: _isUploading ? null : _pickFile,
              icon: _isUploading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Icon(
                      _selectedFile != null ? Icons.refresh : Icons.folder_open,
                      color: Colors.white,
                    ),
              label: Text(
                _isUploading
                    ? 'Uploading...'
                    : _selectedFile != null
                    ? 'Change File'
                    : 'Choose File',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateSection(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.primary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.download, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Download Template',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Download a template file with the correct format and sample data.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _downloadCSVTemplate,
                  icon: Icon(Icons.table_chart, color: AppColors.success),
                  label: Text(
                    'CSV Template',
                    style: TextStyle(color: AppColors.success),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.success),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _downloadExcelTemplate,
                  icon: Icon(Icons.description, color: AppColors.info),
                  label: Text(
                    'Excel Template',
                    style: TextStyle(color: AppColors.info),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.info),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewStep(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepIndicator(theme, isDark),
        const SizedBox(height: 24),

        if (_validationErrors.isNotEmpty) ...[
          _buildErrorCard(theme),
          const SizedBox(height: 16),
        ],

        Text(
          'Data Preview',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        Expanded(child: _buildDataPreviewTable(theme, isDark)),
      ],
    );
  }

  Widget _buildErrorCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: AppColors.error),
              const SizedBox(width: 8),
              Text(
                'Validation Errors',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._validationErrors.map(
            (error) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• $error',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataPreviewTable(ThemeData theme, bool isDark) {
    if (_previewData.isEmpty) {
      return Center(
        child: Text(
          'No data to preview',
          style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[500]),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.grey[800]!.withOpacity(0.6),
                  Colors.grey[900]!.withOpacity(0.4),
                ]
              : [
                  Colors.white.withOpacity(0.8),
                  Colors.grey[50]!.withOpacity(0.6),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(
              AppColors.primary.withOpacity(0.1),
            ),
            columns: const [
              DataColumn(label: Text('Roll Number')),
              DataColumn(label: Text('Student Name')),
              DataColumn(label: Text('Marks')),
              DataColumn(label: Text('Grade')),
              DataColumn(label: Text('Status')),
            ],
            rows: _previewData.take(10).map((data) {
              final isValid = data['isValid'] ?? true;
              return DataRow(
                color: MaterialStateProperty.all(
                  isValid ? null : AppColors.error.withOpacity(0.1),
                ),
                cells: [
                  DataCell(Text(data['rollNumber'] ?? '')),
                  DataCell(Text(data['studentName'] ?? 'N/A')),
                  DataCell(Text(data['marks']?.toString() ?? '')),
                  DataCell(Text(data['grade'] ?? '')),
                  DataCell(
                    Icon(
                      isValid ? Icons.check_circle : Icons.error,
                      color: isValid ? AppColors.success : AppColors.error,
                      size: 20,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmStep(ThemeData theme, bool isDark) {
    final validRecords = _previewData
        .where((data) => data['isValid'] == true)
        .length;
    final invalidRecords = _previewData.length - validRecords;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepIndicator(theme, isDark),
          const SizedBox(height: 32),

          // Summary Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.success.withOpacity(0.1),
                  AppColors.success.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.success.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.summarize, color: AppColors.success, size: 28),
                    const SizedBox(width: 16),
                    Text(
                      'Upload Summary',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryItem(
                        'Total Records',
                        _previewData.length.toString(),
                        Icons.assignment,
                        AppColors.info,
                        theme,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSummaryItem(
                        'Valid Records',
                        validRecords.toString(),
                        Icons.check_circle,
                        AppColors.success,
                        theme,
                      ),
                    ),
                  ],
                ),

                if (invalidRecords > 0) ...[
                  const SizedBox(height: 16),
                  _buildSummaryItem(
                    'Invalid Records',
                    invalidRecords.toString(),
                    Icons.error,
                    AppColors.error,
                    theme,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Notes Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        Colors.grey[800]!.withOpacity(0.6),
                        Colors.grey[900]!.withOpacity(0.4),
                      ]
                    : [
                        Colors.white.withOpacity(0.8),
                        Colors.grey[50]!.withOpacity(0.6),
                      ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upload Notes (Optional)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Add any notes about this bulk upload...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.grey.withOpacity(0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: isDark
                        ? Colors.grey[800]!.withOpacity(0.5)
                        : Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGlassActions(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.grey[800]!.withOpacity(0.8),
                  Colors.grey[900]!.withOpacity(0.6),
                ]
              : [
                  Colors.white.withOpacity(0.8),
                  Colors.grey[50]!.withOpacity(0.6),
                ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        border: Border(
          top: BorderSide(color: AppColors.primary.withOpacity(0.2), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0) ...[
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: TextButton.icon(
                  onPressed: () => setState(() => _currentStep--),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[600],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
          ],

          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: _getActionButtonColors()),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _getActionButtonColors().first.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _getActionButtonEnabled()
                    ? _handleActionButton
                    : null,
                icon: _isProcessing
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Icon(_getActionButtonIcon(), color: Colors.white),
                label: Text(
                  _getActionButtonText(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getActionButtonColors() {
    switch (_currentStep) {
      case 0:
        return [AppColors.info, AppColors.primary];
      case 1:
        return [AppColors.warning, AppColors.info];
      case 2:
        return [AppColors.success, AppColors.success.withOpacity(0.8)];
      default:
        return [AppColors.primary, AppColors.info];
    }
  }

  IconData _getActionButtonIcon() {
    switch (_currentStep) {
      case 0:
        return Icons.arrow_forward;
      case 1:
        return Icons.preview;
      case 2:
        return Icons.upload;
      default:
        return Icons.arrow_forward;
    }
  }

  String _getActionButtonText() {
    if (_isProcessing) return 'Processing...';

    switch (_currentStep) {
      case 0:
        return 'Continue';
      case 1:
        return 'Confirm Data';
      case 2:
        return 'Upload Grades';
      default:
        return 'Continue';
    }
  }

  bool _getActionButtonEnabled() {
    if (_isProcessing) return false;

    switch (_currentStep) {
      case 0:
        return _selectedFile != null;
      case 1:
        return _previewData.isNotEmpty;
      case 2:
        return _previewData.where((data) => data['isValid'] == true).isNotEmpty;
      default:
        return false;
    }
  }

  void _handleActionButton() {
    switch (_currentStep) {
      case 0:
        _processFile();
        break;
      case 1:
        setState(() => _currentStep = 2);
        break;
      case 2:
        _uploadGrades();
        break;
    }
  }

  Future<void> _pickFile() async {
    try {
      setState(() => _isUploading = true);

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx', 'xls'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        PlatformFile file = result.files.first;

        // Check file size (limit to 5MB)
        if (file.size > 5 * 1024 * 1024) {
          _showErrorSnackBar('File size must be less than 5MB');
          return;
        }

        setState(() {
          _selectedFile = File(file.path!);
          _fileName = file.name;
        });
      }
    } catch (e) {
      _showErrorSnackBar('Error picking file: ${e.toString()}');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _processFile() async {
    if (_selectedFile == null) return;

    setState(() => _isProcessing = true);

    try {
      // Reset validation errors
      _validationErrors.clear();

      List<List<String>> csvData;
      final fileName = _fileName?.toLowerCase() ?? '';

      if (fileName.endsWith('.csv')) {
        // Parse CSV file
        csvData = await CsvHelper.parseCsvFile(_selectedFile!);
      } else {
        // For Excel files, use a simplified mock for now
        // In a real app, you'd use an Excel parsing library
        _showErrorSnackBar(
          'Excel files not yet supported. Please use CSV format.',
        );
        return;
      }

      if (csvData.isEmpty) {
        _showErrorSnackBar('File is empty or could not be parsed');
        return;
      }

      // Skip header row if it exists
      final dataRows = csvData.length > 1 && _isHeaderRow(csvData[0])
          ? csvData.skip(1).toList()
          : csvData;

      // Process each row
      _previewData.clear();
      final validStudentIds = <String>[]; // In real app, fetch from database

      for (int i = 0; i < dataRows.length; i++) {
        final row = dataRows[i];
        final rowIndex =
            i +
            (csvData.length > dataRows.length ? 2 : 1); // Account for header

        final validationResult = CsvHelper.validateGradeRow(
          row,
          widget.exam.maxMarks,
          validStudentIds,
        );

        if (!validationResult['isValid']) {
          for (final error in validationResult['errors']) {
            _validationErrors.add('Row $rowIndex: $error');
          }
        }

        _previewData.add({
          'rollNumber': validationResult['rollNumber'],
          'studentName': validationResult['studentName'],
          'marks': validationResult['marks'],
          'grade': validationResult['grade'],
          'isValid': validationResult['isValid'],
          'rowIndex': rowIndex,
        });
      }

      if (_previewData.isEmpty) {
        _showErrorSnackBar('No valid data found in file');
        return;
      }

      setState(() => _currentStep = 1);
    } catch (e) {
      _showErrorSnackBar('Error processing file: ${e.toString()}');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  bool _isHeaderRow(List<String> row) {
    if (row.isEmpty) return false;

    final firstCell = row[0].toLowerCase().trim();
    final headerKeywords = [
      'roll',
      'student',
      'id',
      'number',
      'name',
      'marks',
      'grade',
    ];

    return headerKeywords.any((keyword) => firstCell.contains(keyword));
  }

  Future<void> _uploadGrades() async {
    setState(() => _isProcessing = true);

    try {
      // Simulate grade upload
      await Future.delayed(const Duration(seconds: 3));

      final validData = _previewData.where((data) => data['isValid'] == true);

      // In real app, update grades in database
      for (var data in validData) {
        // Create ExamResult objects and save them
        final result = ExamResult(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          examId: widget.exam.id,
          studentId: data['rollNumber'],
          studentName: data['studentName'],
          studentRollNumber: data['rollNumber'],
          obtainedMarks: data['marks'].toDouble(),
          maxMarks: widget.exam.maxMarks.toDouble(),
          percentage: (data['marks'] / widget.exam.maxMarks) * 100,
          grade: data['grade'],
          gradedAt: DateTime.now(),
          teacherId: 'current_teacher',
        );

        ref.read(examResultsProvider.notifier).addResult(result);
      }

      Navigator.of(context).pop();
      _showSuccessSnackBar('Successfully uploaded ${validData.length} grades');
    } catch (e) {
      _showErrorSnackBar('Error uploading grades: ${e.toString()}');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _downloadCSVTemplate() async {
    try {
      // Get enrolled students for this exam to create a personalized template
      final students = ref.read(studentsProvider);
      final enrolledStudents = students
          .where((student) => widget.exam.enrolledStudents.contains(student.id))
          .toList();

      // Convert to format expected by the service
      final studentData = enrolledStudents
          .map(
            (student) => {
              'rollNumber': student.rollNumber,
              'name': student.name,
            },
          )
          .toList();

      await FileTemplateService.downloadCSVTemplate(
        context: context,
        examTitle: widget.exam.title,
        maxMarks: widget.exam.maxMarks,
        studentData: studentData,
      );
    } catch (e) {
      _showErrorSnackBar('Error downloading CSV template: $e');
    }
  }

  void _downloadExcelTemplate() async {
    try {
      // Get enrolled students for this exam
      final students = ref.read(studentsProvider);
      final enrolledStudents = students
          .where((student) => widget.exam.enrolledStudents.contains(student.id))
          .toList();

      final studentData = enrolledStudents
          .map(
            (student) => {
              'rollNumber': student.rollNumber,
              'name': student.name,
            },
          )
          .toList();

      await FileTemplateService.downloadExcelTemplate(
        context: context,
        examTitle: widget.exam.title,
        maxMarks: widget.exam.maxMarks,
        studentData: studentData,
      );
    } catch (e) {
      _showErrorSnackBar('Error downloading Excel template: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showInfoSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.info, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.info,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
