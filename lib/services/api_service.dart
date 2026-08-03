import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/assignment.dart';
import '../models/attendance_record.dart';
import '../models/mark_record.dart';
import '../models/student.dart';
import '../models/teacher.dart';

class ApiService {
  ApiService()
    : _baseUrl = kIsWeb
          ? 'http://localhost:3000'
          : defaultTargetPlatform == TargetPlatform.android
          ? 'http://10.0.2.2:3000'
          : 'http://localhost:3000';

  final String _baseUrl;

  Uri _uri(String path, [Map<String, String>? queryParameters]) =>
      Uri.parse('$_baseUrl$path').replace(queryParameters: queryParameters);

  Exception _errorFromResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final message = body['error'] as String? ?? 'Request failed';
      return Exception(message);
    } catch (_) {
      return Exception('Request failed (${response.statusCode})');
    }
  }

  Future<List<Teacher>> fetchTeachers({Map<String, String>? query}) async {
    final response = await http.get(_uri('/teachers', query));
    if (response.statusCode != 200) throw _errorFromResponse(response);
    final list = jsonDecode(response.body) as List<dynamic>;
    return list.map((item) => Teacher.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Teacher> createTeacher(Map<String, dynamic> payload) async {
    final response = await http.post(
      _uri('/teachers'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 201) throw _errorFromResponse(response);
    return Teacher.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Teacher> updateTeacher(String id, Map<String, dynamic> payload) async {
    final response = await http.put(
      _uri('/teachers/$id'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) throw _errorFromResponse(response);
    return Teacher.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteTeacher(String id) async {
    final response = await http.delete(_uri('/teachers/$id'));
    if (response.statusCode != 200) throw _errorFromResponse(response);
  }

  Future<List<Student>> fetchStudents({Map<String, String>? query}) async {
    final response = await http.get(_uri('/students', query));
    if (response.statusCode != 200) throw _errorFromResponse(response);
    final list = jsonDecode(response.body) as List<dynamic>;
    return list.map((item) => Student.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Student> createStudent(Map<String, dynamic> payload) async {
    final response = await http.post(
      _uri('/students'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 201) throw _errorFromResponse(response);
    return Student.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Student> updateStudent(String id, Map<String, dynamic> payload) async {
    final response = await http.put(
      _uri('/students/$id'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) throw _errorFromResponse(response);
    return Student.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteStudent(String id) async {
    final response = await http.delete(_uri('/students/$id'));
    if (response.statusCode != 200) throw _errorFromResponse(response);
  }

  Future<List<AttendanceRecord>> fetchAttendance({
    Map<String, String>? query,
  }) async {
    final response = await http.get(_uri('/attendance', query));
    if (response.statusCode != 200) throw _errorFromResponse(response);
    final list = jsonDecode(response.body) as List<dynamic>;
    return list.map((item) => AttendanceRecord.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<AttendanceRecord> createAttendance(Map<String, dynamic> payload) async {
    final response = await http.post(
      _uri('/attendance'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 201) throw _errorFromResponse(response);
    return AttendanceRecord.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<AttendanceRecord> updateAttendance(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final response = await http.put(
      _uri('/attendance/$id'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) throw _errorFromResponse(response);
    return AttendanceRecord.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteAttendance(int id) async {
    final response = await http.delete(_uri('/attendance/$id'));
    if (response.statusCode != 200) throw _errorFromResponse(response);
  }

  Future<List<MarkRecord>> fetchMarks({Map<String, String>? query}) async {
    final response = await http.get(_uri('/marks', query));
    if (response.statusCode != 200) throw _errorFromResponse(response);
    final list = jsonDecode(response.body) as List<dynamic>;
    return list.map((item) => MarkRecord.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<MarkRecord> createMark(Map<String, dynamic> payload) async {
    final response = await http.post(
      _uri('/marks'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 201) throw _errorFromResponse(response);
    return MarkRecord.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<MarkRecord> updateMark(int id, Map<String, dynamic> payload) async {
    final response = await http.put(
      _uri('/marks/$id'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) throw _errorFromResponse(response);
    return MarkRecord.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteMark(int id) async {
    final response = await http.delete(_uri('/marks/$id'));
    if (response.statusCode != 200) throw _errorFromResponse(response);
  }

  Future<List<Assignment>> fetchAssignments({Map<String, String>? query}) async {
    final response = await http.get(_uri('/assignments', query));
    if (response.statusCode != 200) throw _errorFromResponse(response);
    final list = jsonDecode(response.body) as List<dynamic>;
    return list.map((item) => Assignment.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Assignment> saveAssignment({
    required String teacherId,
    required List<String> studentIds,
  }) async {
    final response = await http.post(
      _uri('/assignments'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'teacherId': teacherId, 'studentIds': studentIds}),
    );
    if (response.statusCode != 200) throw _errorFromResponse(response);
    return Assignment.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteAssignment(int id) async {
    final response = await http.delete(_uri('/assignments/$id'));
    if (response.statusCode != 200) throw _errorFromResponse(response);
  }
}
