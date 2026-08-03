import 'package:flutter/material.dart';

import '../models/assignment.dart';
import '../models/attendance_record.dart';
import '../models/mark_record.dart';
import '../models/student.dart';
import '../models/teacher.dart';
import '../services/api_service.dart';

enum UserRole { admin, teacher }

class AppProvider extends ChangeNotifier {
  AppProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  bool _initialized = false;
  bool _loading = false;
  String? _error;
  UserRole _role = UserRole.admin;
  String? _activeTeacherId;

  List<Teacher> _teachers = [];
  List<Student> _students = [];
  List<AttendanceRecord> _attendance = [];
  List<MarkRecord> _marks = [];
  List<Assignment> _assignments = [];

  bool get loading => _loading;
  String? get error => _error;
  UserRole get role => _role;
  String? get activeTeacherId => _activeTeacherId;
  List<Teacher> get teachers => _teachers;
  List<Student> get students => _students;
  List<AttendanceRecord> get attendance => _attendance;
  List<MarkRecord> get marks => _marks;
  List<Assignment> get assignments => _assignments;

  Future<void> initialize() async {
    if (_initialized) return;
    await refreshAll();
    _initialized = true;
  }

  Future<void> _execute(Future<void> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshAll() async {
    await _execute(() async {
      final teachers = await _apiService.fetchTeachers();
      final students = await _apiService.fetchStudents();
      final attendance = await _apiService.fetchAttendance();
      final marks = await _apiService.fetchMarks();
      final assignments = await _apiService.fetchAssignments();
      _teachers = teachers;
      _students = students;
      _attendance = attendance;
      _marks = marks;
      _assignments = assignments;
      if (_activeTeacherId == null && _teachers.isNotEmpty) {
        _activeTeacherId = _teachers.first.id;
      }
    });
  }

  void setRole(UserRole role) {
    _role = role;
    notifyListeners();
  }

  void setActiveTeacher(String? teacherId) {
    _activeTeacherId = teacherId;
    notifyListeners();
  }

  List<String> assignedStudentIds(String teacherId) {
    final assignment = _assignments
        .where((item) => item.teacherId == teacherId)
        .toList();
    if (assignment.isEmpty) return [];
    return assignment.first.studentIds;
  }

  List<Student> assignedStudentsForTeacher(String teacherId) {
    final ids = assignedStudentIds(teacherId).toSet();
    return _students.where((student) => ids.contains(student.id)).toList();
  }

  Teacher? teacherById(String? id) {
    if (id == null) return null;
    for (final teacher in _teachers) {
      if (teacher.id == id) return teacher;
    }
    return null;
  }

  Map<String, num> get adminStats {
    final avgMarks = _marks.isEmpty
        ? 0.0
        : _marks.map((m) => m.percentage).reduce((a, b) => a + b) /
              _marks.length;
    return {
      'totalTeachers': _teachers.length,
      'totalStudents': _students.length,
      'totalAttendance': _attendance.length,
      'averageMarks': avgMarks,
    };
  }

  Map<String, num> teacherStats(String teacherId) {
    final assigned = assignedStudentsForTeacher(teacherId);
    final assignedIds = assigned.map((e) => e.id).toSet();
    final teacherAttendance = _attendance
        .where((record) => assignedIds.contains(record.studentId))
        .toList();
    final teacherMarks = _marks
        .where((record) => assignedIds.contains(record.studentId))
        .toList();

    final presentCount = teacherAttendance
        .where((record) => record.status == 'Present')
        .length;
    final attendancePercent = teacherAttendance.isEmpty
        ? 0.0
        : (presentCount / teacherAttendance.length) * 100;
    final averageMarks = teacherMarks.isEmpty
        ? 0.0
        : teacherMarks.map((m) => m.percentage).reduce((a, b) => a + b) /
              teacherMarks.length;
    final highest = teacherMarks.isEmpty
        ? 0.0
        : teacherMarks
              .map((m) => m.marksObtained)
              .reduce((a, b) => a > b ? a : b);
    final lowest = teacherMarks.isEmpty
        ? 0.0
        : teacherMarks
              .map((m) => m.marksObtained)
              .reduce((a, b) => a < b ? a : b);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todaysAttendance = teacherAttendance
        .where((record) => record.date == today)
        .length;

    return {
      'studentCount': assigned.length,
      'attendancePercent': attendancePercent,
      'averageMarks': averageMarks,
      'highestMark': highest,
      'lowestMark': lowest,
      'todaysAttendance': todaysAttendance,
    };
  }

  List<String> teacherActivities(String teacherId) {
    final ids = assignedStudentIds(teacherId).toSet();
    final attendanceActivity = _attendance
        .where((record) => ids.contains(record.studentId))
        .map(
          (record) =>
              '${record.date}: ${record.studentName} - ${record.status}',
        )
        .toList();
    final marksActivity = _marks
        .where((record) => ids.contains(record.studentId))
        .map(
          (record) =>
              '${record.subject} ${record.testName}: ${record.studentName} ${record.grade}',
        )
        .toList();

    final combined = [...attendanceActivity, ...marksActivity];
    combined.sort((a, b) => b.compareTo(a));
    return combined.take(6).toList();
  }

  Future<void> addTeacher(Map<String, dynamic> payload) async {
    await _execute(() async {
      await _apiService.createTeacher(payload);
      _teachers = await _apiService.fetchTeachers();
    });
  }

  Future<void> updateTeacher(String id, Map<String, dynamic> payload) async {
    await _execute(() async {
      await _apiService.updateTeacher(id, payload);
      _teachers = await _apiService.fetchTeachers();
    });
  }

  Future<void> deleteTeacher(String id) async {
    await _execute(() async {
      await _apiService.deleteTeacher(id);
      _teachers = await _apiService.fetchTeachers();
      _assignments = await _apiService.fetchAssignments();
    });
  }

  Future<void> addStudent(Map<String, dynamic> payload) async {
    await _execute(() async {
      await _apiService.createStudent(payload);
      _students = await _apiService.fetchStudents();
      _assignments = await _apiService.fetchAssignments();
    });
  }

  Future<void> updateStudent(String id, Map<String, dynamic> payload) async {
    await _execute(() async {
      await _apiService.updateStudent(id, payload);
      _students = await _apiService.fetchStudents();
      _assignments = await _apiService.fetchAssignments();
    });
  }

  Future<void> deleteStudent(String id) async {
    await _execute(() async {
      await _apiService.deleteStudent(id);
      _students = await _apiService.fetchStudents();
      _attendance = await _apiService.fetchAttendance();
      _marks = await _apiService.fetchMarks();
      _assignments = await _apiService.fetchAssignments();
    });
  }

  Future<void> addAttendance(Map<String, dynamic> payload) async {
    await _execute(() async {
      await _apiService.createAttendance(payload);
      _attendance = await _apiService.fetchAttendance();
    });
  }

  Future<void> updateAttendance(int id, Map<String, dynamic> payload) async {
    await _execute(() async {
      await _apiService.updateAttendance(id, payload);
      _attendance = await _apiService.fetchAttendance();
    });
  }

  Future<void> deleteAttendance(int id) async {
    await _execute(() async {
      await _apiService.deleteAttendance(id);
      _attendance = await _apiService.fetchAttendance();
    });
  }

  Future<void> addMark(Map<String, dynamic> payload) async {
    await _execute(() async {
      await _apiService.createMark(payload);
      _marks = await _apiService.fetchMarks();
    });
  }

  Future<void> updateMark(int id, Map<String, dynamic> payload) async {
    await _execute(() async {
      await _apiService.updateMark(id, payload);
      _marks = await _apiService.fetchMarks();
    });
  }

  Future<void> deleteMark(int id) async {
    await _execute(() async {
      await _apiService.deleteMark(id);
      _marks = await _apiService.fetchMarks();
    });
  }

  Future<void> saveAssignment(String teacherId, List<String> studentIds) async {
    await _execute(() async {
      await _apiService.saveAssignment(
        teacherId: teacherId,
        studentIds: studentIds,
      );
      _assignments = await _apiService.fetchAssignments();
    });
  }
}
