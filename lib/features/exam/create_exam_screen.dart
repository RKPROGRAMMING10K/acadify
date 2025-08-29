import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme.dart';
import '../../models/exam_models.dart';
import '../../providers/exam_providers.dart';

class CreateExamScreen extends ConsumerStatefulWidget {
  final Exam? existingExam;

  const CreateExamScreen({super.key, this.existingExam});

  @override
  ConsumerState<CreateExamScreen> createState() => _CreateExamScreenState();
}

class _CreateExamScreenState extends ConsumerState<CreateExamScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  // Form controllers
  late final TextEditingController _titleController;
  late final TextEditingController _subjectController;
  late final TextEditingController _syllabusController;
  late final TextEditingController _instructionsController;
  late final TextEditingController _roomController;
  late final TextEditingController _maxMarksController;

  // Form state
  String _selectedExamType = 'Quiz';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _startTime = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 12, minute: 0);
  List<String> _selectedStudents = [];
  bool _isPublished = false;
  bool _isLoading = false;

  final List<String> _examTypes = [
    'Quiz',
    'Unit Test',
    'Mid-term Exam',
    'Final Exam',
    'Practical Exam',
    'Lab Report',
    'Assignment',
    'Project',
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeControllers();

    if (widget.existingExam != null) {
      _populateFormWithExistingData();
    }
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  void _initializeControllers() {
    _titleController = TextEditingController();
    _subjectController = TextEditingController();
    _syllabusController = TextEditingController();
    _instructionsController = TextEditingController();
    _roomController = TextEditingController();
    _maxMarksController = TextEditingController(text: '100');
  }

  void _populateFormWithExistingData() {
    final exam = widget.existingExam!;
    _titleController.text = exam.title;
    _subjectController.text = exam.subject;
    _syllabusController.text = exam.syllabus;
    _instructionsController.text = exam.instructions;
    _roomController.text = exam.room;
    _maxMarksController.text = exam.maxMarks.toString();

    // Ensure the exam type exists in the dropdown list, otherwise use default
    _selectedExamType = _examTypes.contains(exam.examType)
        ? exam.examType
        : _examTypes.first;

    _selectedDate = exam.examDate;
    _selectedStudents = List.from(exam.enrolledStudents);
    _isPublished = exam.isPublished;

    // Parse start and end times
    _startTime = _parseTimeString(exam.startTime);
    _endTime = _parseTimeString(exam.endTime);
  }

  TimeOfDay _parseTimeString(String timeString) {
    try {
      final parts = timeString.split(' ');
      final timePart = parts[0];
      final period = parts.length > 1 ? parts[1] : '';

      final timeComponents = timePart.split(':');
      int hour = int.parse(timeComponents[0]);
      final minute = int.parse(timeComponents[1]);

      if (period.toLowerCase() == 'pm' && hour != 12) {
        hour += 12;
      } else if (period.toLowerCase() == 'am' && hour == 12) {
        hour = 0;
      }

      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      return const TimeOfDay(hour: 10, minute: 0);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _titleController.dispose();
    _subjectController.dispose();
    _syllabusController.dispose();
    _instructionsController.dispose();
    _roomController.dispose();
    _maxMarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existingExam != null;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: _buildAppBar(context, theme, isEditing),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFormSection(
                  'Basic Information',
                  Icons.info,
                  AppColors.info,
                  [
                    _buildTitleField(),
                    const SizedBox(height: 16),
                    _buildSubjectField(),
                    const SizedBox(height: 16),
                    _buildExamTypeDropdown(),
                  ],
                ),

                const SizedBox(height: 24),

                _buildFormSection(
                  'Schedule & Location',
                  Icons.schedule,
                  AppColors.primary,
                  [
                    _buildDatePicker(),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildStartTimePicker()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildEndTimePicker()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildRoomField(),
                    const SizedBox(height: 16),
                    _buildMaxMarksField(),
                  ],
                ),

                const SizedBox(height: 24),

                _buildFormSection(
                  'Details',
                  Icons.description,
                  AppColors.warning,
                  [
                    _buildSyllabusField(),
                    const SizedBox(height: 16),
                    _buildInstructionsField(),
                  ],
                ),

                const SizedBox(height: 24),

                _buildFormSection('Students', Icons.group, AppColors.success, [
                  _buildStudentSelection(),
                ]),

                const SizedBox(height: 24),

                _buildPublishToggle(),

                const SizedBox(height: 32),

                _buildActionButtons(isEditing),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    ThemeData theme,
    bool isEditing,
  ) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primary.withOpacity(0.8),
              AppColors.info.withOpacity(0.6),
            ],
          ),
        ),
      ),
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEditing ? 'Edit Exam' : 'Create New Exam',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            isEditing ? 'Update exam details' : 'Set up your exam',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection(
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: InputDecoration(
        labelText: 'Exam Title',
        hintText: 'e.g., Mathematics Mid-term Exam',
        prefixIcon: Icon(Icons.title, color: AppColors.info),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter exam title';
        }
        return null;
      },
    );
  }

  Widget _buildSubjectField() {
    return TextFormField(
      controller: _subjectController,
      decoration: InputDecoration(
        labelText: 'Subject',
        hintText: 'e.g., Mathematics, Physics, Chemistry',
        prefixIcon: Icon(Icons.subject, color: AppColors.info),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter subject';
        }
        return null;
      },
    );
  }

  Widget _buildExamTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedExamType,
      decoration: InputDecoration(
        labelText: 'Exam Type',
        prefixIcon: Icon(Icons.category, color: AppColors.info),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: _examTypes.map((type) {
        return DropdownMenuItem<String>(value: type, child: Text(type));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedExamType = value!;
        });
      },
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: _selectDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Exam Date',
          prefixIcon: Icon(Icons.calendar_today, color: AppColors.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _buildStartTimePicker() {
    return InkWell(
      onTap: () => _selectTime(true),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Start Time',
          prefixIcon: Icon(Icons.access_time, color: AppColors.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          _startTime.format(context),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _buildEndTimePicker() {
    return InkWell(
      onTap: () => _selectTime(false),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'End Time',
          prefixIcon: Icon(Icons.access_time_filled, color: AppColors.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          _endTime.format(context),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _buildRoomField() {
    return TextFormField(
      controller: _roomController,
      decoration: InputDecoration(
        labelText: 'Room/Location',
        hintText: 'e.g., Room 101, Lab-A, Online',
        prefixIcon: Icon(Icons.location_on, color: AppColors.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter room/location';
        }
        return null;
      },
    );
  }

  Widget _buildMaxMarksField() {
    return TextFormField(
      controller: _maxMarksController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Maximum Marks',
        hintText: 'e.g., 100',
        prefixIcon: Icon(Icons.grade, color: AppColors.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter maximum marks';
        }
        final marks = int.tryParse(value);
        if (marks == null || marks <= 0) {
          return 'Please enter valid marks';
        }
        return null;
      },
    );
  }

  Widget _buildSyllabusField() {
    return TextFormField(
      controller: _syllabusController,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: 'Syllabus/Topics',
        hintText: 'Enter the syllabus or topics to be covered...',
        prefixIcon: Icon(Icons.menu_book, color: AppColors.warning),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildInstructionsField() {
    return TextFormField(
      controller: _instructionsController,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: 'Instructions',
        hintText: 'Special instructions for students...',
        prefixIcon: Icon(Icons.description, color: AppColors.warning),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildStudentSelection() {
    final students = ref.watch(studentsProvider);
    final activeStudents = students.where((s) => s.isActive).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Enrolled Students (${_selectedStudents.length})',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedStudents = activeStudents
                          .map((s) => s.id)
                          .toList();
                    });
                  },
                  child: const Text('Select All'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedStudents.clear();
                    });
                  },
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 12),

        Container(
          constraints: const BoxConstraints(maxHeight: 200),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: activeStudents.length,
            itemBuilder: (context, index) {
              final student = activeStudents[index];
              final isSelected = _selectedStudents.contains(student.id);

              return CheckboxListTile(
                value: isSelected,
                onChanged: (selected) {
                  setState(() {
                    if (selected == true) {
                      _selectedStudents.add(student.id);
                    } else {
                      _selectedStudents.remove(student.id);
                    }
                  });
                },
                title: Text(student.name),
                subtitle: Text(
                  '${student.rollNumber} • ${student.className}-${student.section}',
                ),
                activeColor: AppColors.success,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPublishToggle() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isPublished
              ? AppColors.success.withOpacity(0.3)
              : AppColors.warning.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (_isPublished ? AppColors.success : AppColors.warning)
                  .withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _isPublished ? Icons.publish : Icons.drafts,
              color: _isPublished ? AppColors.success : AppColors.warning,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isPublished ? 'Published' : 'Save as Draft',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _isPublished ? AppColors.success : AppColors.warning,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isPublished
                      ? 'Students can see this exam'
                      : 'Students cannot see this exam yet',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Switch(
            value: _isPublished,
            onChanged: (value) {
              setState(() {
                _isPublished = value;
              });
            },
            activeColor: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isEditing) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveExam,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    isEditing ? 'Update Exam' : 'Create Exam',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(bool isStartTime) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
    );

    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _saveExam() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedStudents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select at least one student'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final duration =
          (_endTime.hour * 60 + _endTime.minute) -
          (_startTime.hour * 60 + _startTime.minute);

      final exam = Exam(
        id: widget.existingExam?.id ?? const Uuid().v4(),
        title: _titleController.text.trim(),
        subject: _subjectController.text.trim(),
        examType: _selectedExamType,
        examDate: _selectedDate,
        startTime: _startTime.format(context),
        endTime: _endTime.format(context),
        duration: duration,
        room: _roomController.text.trim(),
        syllabus: _syllabusController.text.trim(),
        maxMarks: int.parse(_maxMarksController.text),
        instructions: _instructionsController.text.trim(),
        teacherId: 'current_teacher', // In real app, get from auth
        teacherName: 'Current Teacher',
        enrolledStudents: _selectedStudents,
        isPublished: _isPublished,
        createdAt: widget.existingExam?.createdAt ?? DateTime.now(),
      );

      if (widget.existingExam != null) {
        ref.read(examProvider.notifier).updateExam(exam);
      } else {
        ref.read(examProvider.notifier).addExam(exam);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existingExam != null
                ? 'Exam updated successfully'
                : 'Exam created successfully',
          ),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving exam: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
