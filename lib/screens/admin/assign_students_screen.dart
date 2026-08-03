import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/empty_state.dart';

class AssignStudentsScreen extends StatefulWidget {
  const AssignStudentsScreen({super.key});

  @override
  State<AssignStudentsScreen> createState() => _AssignStudentsScreenState();
}

class _AssignStudentsScreenState extends State<AssignStudentsScreen> {
  String? _teacherId;
  final Set<String> _selectedStudents = {};
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final teachers = provider.teachers;
    final students = provider.students;
    _teacherId ??= teachers.isNotEmpty ? teachers.first.id : null;

    final query = _searchController.text.trim().toLowerCase();
    final filteredStudents = students.where((student) {
      return query.isEmpty ||
          student.name.toLowerCase().contains(query) ||
          student.rollNumber.toLowerCase().contains(query);
    }).toList();

    if (_teacherId != null && _selectedStudents.isEmpty) {
      _selectedStudents.addAll(provider.assignedStudentIds(_teacherId!));
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _teacherId,
                  decoration: const InputDecoration(
                    labelText: 'Select Teacher',
                    border: OutlineInputBorder(),
                  ),
                  items: teachers
                      .map((teacher) => DropdownMenuItem(
                            value: teacher.id,
                            child: Text('${teacher.fullName} (${teacher.id})'),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _teacherId = value;
                      _selectedStudents
                        ..clear()
                        ..addAll(provider.assignedStudentIds(value));
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _teacherId == null ? null : () => _saveAssignment(context, provider),
                icon: const Icon(Icons.save),
                label: const Text('Save Assignment'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Search students',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filteredStudents.isEmpty
                ? const EmptyState(
                    title: 'No students found',
                    subtitle: 'Add students or change your search.',
                  )
                : ListView.builder(
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];
                      final selected = _selectedStudents.contains(student.id);
                      return CheckboxListTile(
                        value: selected,
                        title: Text('${student.name} (${student.rollNumber})'),
                        subtitle: Text('${student.department} - Year ${student.year}${student.section}'),
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _selectedStudents.add(student.id);
                            } else {
                              _selectedStudents.remove(student.id);
                            }
                          });
                        },
                      );
                    },
                  ),
          ),
          const Divider(),
          Expanded(
            child: teachers.isEmpty
                ? const EmptyState(
                    title: 'No teachers found',
                    subtitle: 'Please add teachers first.',
                  )
                : ListView(
                    children: teachers.map((teacher) {
                      final assigned = provider.assignedStudentsForTeacher(teacher.id);
                      return ExpansionTile(
                        title: Text('${teacher.fullName} (${teacher.id})'),
                        subtitle: Text('Assigned students: ${assigned.length}'),
                        children: assigned
                            .map(
                              (student) => ListTile(
                                dense: true,
                                title: Text(student.name),
                                subtitle: Text(
                                  'Roll: ${student.rollNumber} | ${student.department} ${student.year}${student.section}',
                                ),
                              ),
                            )
                            .toList(),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAssignment(BuildContext context, AppProvider provider) async {
    final teacherId = _teacherId;
    if (teacherId == null) return;
    try {
      await provider.saveAssignment(teacherId, _selectedStudents.toList());
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assignment saved')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
