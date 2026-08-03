import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/attendance_record.dart';
import '../../models/student.dart';
import '../../providers/app_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/pagination_controls.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _searchController = TextEditingController();
  String _statusFilter = 'All';
  int _page = 1;
  final int _pageSize = 8;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final teacherId = provider.activeTeacherId;
    if (teacherId == null) {
      return const EmptyState(title: 'No teacher selected', subtitle: 'Select a teacher to continue.');
    }

    final assignedStudents = provider.assignedStudentsForTeacher(teacherId);
    final assignedIds = assignedStudents.map((s) => s.id).toSet();
    final query = _searchController.text.trim().toLowerCase();

    final records = provider.attendance.where((record) => assignedIds.contains(record.studentId)).where((record) {
      final searchMatch =
          query.isEmpty ||
          record.studentName.toLowerCase().contains(query) ||
          record.status.toLowerCase().contains(query);
      final statusMatch = _statusFilter == 'All' || record.status == _statusFilter;
      return searchMatch && statusMatch;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final present = records.where((record) => record.status == 'Present').length;
    final absent = records.where((record) => record.status == 'Absent').length;
    final percent = records.isEmpty ? 0.0 : (present / records.length) * 100;

    final totalPages = records.isEmpty ? 1 : (records.length / _pageSize).ceil();
    if (_page > totalPages) _page = totalPages;
    final start = (_page - 1) * _pageSize;
    final end = (start + _pageSize).clamp(0, records.length);
    final pageData = records.sublist(start, end);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Chip(label: Text('Total Present: $present')),
              Chip(label: Text('Total Absent: $absent')),
              Chip(label: Text('Attendance %: ${percent.toStringAsFixed(1)}')),
              SizedBox(
                width: 250,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search attendance',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              DropdownButton<String>(
                value: _statusFilter,
                items: const [
                  DropdownMenuItem(value: 'All', child: Text('All Status')),
                  DropdownMenuItem(value: 'Present', child: Text('Present')),
                  DropdownMenuItem(value: 'Absent', child: Text('Absent')),
                  DropdownMenuItem(value: 'Late', child: Text('Late')),
                ],
                onChanged: (value) => setState(() => _statusFilter = value ?? 'All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: pageData.isEmpty
              ? const EmptyState(
                  title: 'No attendance records',
                  subtitle: 'Mark attendance to see records here.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Student')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: pageData
                        .map(
                          (record) => DataRow(
                            cells: [
                              DataCell(Text(record.date)),
                              DataCell(Text(record.studentName)),
                              DataCell(Text(record.status)),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => _openForm(context, provider, record, assignedStudents),
                                      icon: const Icon(Icons.edit),
                                    ),
                                    IconButton(
                                      onPressed: () => _delete(context, provider, record),
                                      icon: const Icon(Icons.delete),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => _openForm(context, provider, null, assignedStudents),
                icon: const Icon(Icons.add),
                label: const Text('Mark Attendance'),
              ),
              const Spacer(),
              PaginationControls(
                page: _page,
                totalPages: totalPages,
                onPrevious: () => setState(() => _page -= 1),
                onNext: () => setState(() => _page += 1),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _delete(
    BuildContext context,
    AppProvider provider,
    AttendanceRecord record,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Attendance'),
        content: const Text('Delete selected attendance record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !context.mounted) return;

    try {
      await provider.deleteAttendance(record.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Attendance deleted')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _openForm(
    BuildContext context,
    AppProvider provider,
    AttendanceRecord? record,
    List<Student> students,
  ) async {
    final teacherId = provider.activeTeacherId;
    if (teacherId == null || students.isEmpty) return;

    final formKey = GlobalKey<FormState>();
    final dateController = TextEditingController(
      text: record?.date ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    String selectedStudentId = record?.studentId ?? students.first.id;
    String selectedStatus = record?.status ?? 'Present';

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(record == null ? 'Mark Attendance' : 'Edit Attendance'),
          content: SizedBox(
            width: 450,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: dateController,
                    decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Date is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedStudentId,
                    items: students
                        .map(
                          (student) =>
                              DropdownMenuItem(value: student.id, child: Text(student.name)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setStateDialog(() {
                        selectedStudentId = value;
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Student'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    items: const [
                      DropdownMenuItem(value: 'Present', child: Text('Present')),
                      DropdownMenuItem(value: 'Absent', child: Text('Absent')),
                      DropdownMenuItem(value: 'Late', child: Text('Late')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setStateDialog(() {
                        selectedStatus = value;
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Status'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(context).pop(true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (save != true || !context.mounted) return;
    final payload = {
      'date': dateController.text.trim(),
      'studentId': selectedStudentId,
      'teacherId': teacherId,
      'status': selectedStatus,
    };

    try {
      if (record == null) {
        await provider.addAttendance(payload);
      } else {
        await provider.updateAttendance(record.id, payload);
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(record == null ? 'Attendance added' : 'Attendance updated')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
