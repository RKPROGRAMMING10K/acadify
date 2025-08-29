# Bulk Grade Upload Feature

## Overview
The bulk grade upload feature allows teachers to upload student grades in bulk using CSV or Excel files instead of entering grades manually for each student.

## Features

### 1. Beautiful Glass Morphism UI
- Modern glass-style dialog with gradient effects
- Smooth animations and transitions
- Step-by-step wizard interface
- Dark/Light theme support

### 2. Template Generation
- **CSV Template**: Generates CSV files with proper headers and enrolled student data
- **Excel Template**: Creates Excel-compatible CSV files with UTF-8 BOM
- **Personalized Data**: Templates include actual enrolled students for the exam
- **Auto Download**: Files are saved to device downloads folder
- **Share Feature**: Templates can be shared via system share dialog

### 3. File Validation
- **Format Support**: CSV files (Excel support planned)
- **Structure Validation**: Checks for required columns (Roll Number, Obtained Marks)
- **Data Validation**: Validates marks against maximum allowed marks
- **Error Reporting**: Detailed error messages for invalid data
- **Preview Mode**: Shows data preview before upload

### 4. Smart Processing
- **Header Detection**: Automatically detects and skips header rows
- **Comment Support**: Skips comment lines starting with '#'
- **Grade Calculation**: Auto-calculates grades based on percentage
- **Batch Processing**: Handles multiple student records efficiently

## How to Use

### Step 1: Access Bulk Grading
1. Navigate to Grade Posting screen for any exam
2. Click the menu button (⋮) in the app bar
3. Select "Bulk Grading" option

### Step 2: Download Template
1. In the bulk grading dialog, scroll down to "Download Template" section
2. Click "CSV Template" or "Excel Template" button
3. The template file will be downloaded with enrolled student data
4. Open the file in Excel, Google Sheets, or any spreadsheet application

### Step 3: Fill in Grades
1. Fill in the "Obtained Marks" column for each student
2. Leave the "Grade" column empty (will be auto-calculated)
3. Save the file in CSV format

### Step 4: Upload File
1. Click "Choose File" in the upload section
2. Select your completed CSV file
3. Click "Continue" to validate and preview the data

### Step 5: Preview and Confirm
1. Review the data preview table
2. Check for any validation errors
3. Add optional notes about the upload
4. Click "Upload Grades" to complete the process

## File Format

### Required Columns
- **Roll Number**: Student's roll number or ID (required)
- **Student Name**: Student's full name (optional)
- **Obtained Marks**: Marks obtained by the student (required)
- **Grade**: Letter grade (optional - will be auto-calculated)

### Sample CSV Format
```csv
# Bulk Grade Upload Template
# Exam: Mathematics Mid-Term Exam
# Maximum Marks: 100
# Generated: 2025-08-28T10:30:00.000
# Instructions:
# 1. Fill in the Obtained Marks column
# 2. Grade will be auto-calculated (leave blank)
# 3. Save and upload this file
#
Roll Number,Student Name,Obtained Marks,Grade
2021001,John Doe,85,
2021002,Jane Smith,92,
2021003,Bob Wilson,78,
2021004,Alice Johnson,88,
```

## Grade Calculation
Grades are automatically calculated based on percentage:
- **A+**: 90-100%
- **A**: 80-89%
- **B+**: 70-79%
- **B**: 60-69%
- **C+**: 50-59%
- **C**: 40-49%
- **D**: 30-39%
- **F**: Below 30%

## Error Handling
The system validates:
- File format (CSV/Excel)
- Required columns presence
- Mark range (0 to maximum marks)
- Duplicate entries
- Empty required fields

## Technical Implementation

### Key Files
- `lib/features/exam/widgets/bulk_grading_dialog.dart` - Main dialog UI
- `lib/core/services/file_template_service.dart` - File handling service
- `lib/core/utils/csv_helper.dart` - CSV parsing and validation

### Dependencies
- `file_picker`: For file selection
- `path_provider`: For accessing downloads directory
- `share_plus`: For sharing template files

## Future Enhancements
1. **Excel Support**: Full Excel file parsing using packages like `excel`
2. **Batch Validation**: Pre-upload validation against enrolled students
3. **Undo Feature**: Option to revert bulk uploads
4. **Grade Templates**: Custom grade calculation schemes
5. **Audit Trail**: Track all bulk upload activities
6. **Email Integration**: Send grade reports to students automatically

## Benefits
- **Time Saving**: Upload grades for entire class in seconds
- **Error Reduction**: Validation prevents common data entry errors
- **Consistency**: Standardized format ensures data integrity
- **Flexibility**: Support for various file formats and data sources
- **User Experience**: Beautiful UI with step-by-step guidance
