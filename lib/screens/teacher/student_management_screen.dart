import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/student.dart';
import '../../providers/app_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/pagination_controls.dart';

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() => _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final _searchController = TextEditingController();
  String _departmentFilter = 'All';
  String _yearFilter = 'All';
  String _sectionFilter = 'All';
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
      return const EmptyState(
        title: 'No teacher selected',
        subtitle: 'Select a teacher from the top bar.',
      );
    }

    final students = provider.assignedStudentsForTeacher(teacherId);
    final departments = <String>{'All', ...students.map((e) => e.department)};
    final years = <String>{'All', ...students.map((e) => e.year)};
    final sections = <String>{'All', ...students.map((e) => e.section)};
    final query = _searchController.text.trim().toLowerCase();

    final filtered = students.where((student) {
      final searchMatch =
          query.isEmpty ||
          student.name.toLowerCase().contains(query) ||
          student.rollNumber.toLowerCase().contains(query) ||
          student.registerNumber.toLowerCase().contains(query);
      final departmentMatch = _departmentFilter == 'All' || student.department == _departmentFilter;
      final yearMatch = _yearFilter == 'All' || student.year == _yearFilter;
      final sectionMatch = _sectionFilter == 'All' || student.section == _sectionFilter;
      return searchMatch && departmentMatch && yearMatch && sectionMatch;
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final totalPages = filtered.isEmpty ? 1 : (filtered.length / _pageSize).ceil();
    if (_page > totalPages) _page = totalPages;
    final start = (_page - 1) * _pageSize;
    final end = (start + _pageSize).clamp(0, filtered.length);
    final pageData = filtered.sublist(start, end);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 260,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search students',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              DropdownButton<String>(
                value: _departmentFilter,
                items: departments
                    .map((value) => DropdownMenuItem(value: value, child: Text('Dept: $value')))
                    .toList(),
                onChanged: (value) => setState(() => _departmentFilter = value ?? 'All'),
              ),
              DropdownButton<String>(
                value: _yearFilter,
                items: years
                    .map((value) => DropdownMenuItem(value: value, child: Text('Year: $value')))
                    .toList(),
                onChanged: (value) => setState(() => _yearFilter = value ?? 'All'),
              ),
              DropdownButton<String>(
                value: _sectionFilter,
                items: sections
                    .map((value) => DropdownMenuItem(value: value, child: Text('Sec: $value')))
                    .toList(),
                onChanged: (value) => setState(() => _sectionFilter = value ?? 'All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: pageData.isEmpty
              ? const EmptyState(
                  title: 'No students available',
                  subtitle: 'Use Add Student to create and assign students.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Roll')),
                      DataColumn(label: Text('Department')),
                      DataColumn(label: Text('Year/Sec')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: pageData
                        .map(
                          (student) => DataRow(
                            cells: [
                              DataCell(Text(student.id)),
                              DataCell(Text(student.name)),
                              DataCell(Text(student.rollNumber)),
                              DataCell(Text(student.department)),
                              DataCell(Text('${student.year}/${student.section}')),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => _openStudentForm(context, provider, student),
                                      icon: const Icon(Icons.edit),
                                    ),
                                    IconButton(
                                      onPressed: () => _deleteStudent(context, provider, student),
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
                onPressed: () => _openStudentForm(context, provider, null),
                icon: const Icon(Icons.add),
                label: const Text('Add Student'),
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

  Future<void> _deleteStudent(
    BuildContext context,
    AppProvider provider,
    Student student,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Delete ${student.name}?'),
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
      await provider.deleteStudent(student.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Student deleted')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _openStudentForm(
    BuildContext context,
    AppProvider provider,
    Student? student,
  ) async {
    final teacherId = provider.activeTeacherId;
    if (teacherId == null) return;

    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: student?.name ?? '');
    final rollNumber = TextEditingController(text: student?.rollNumber ?? '');
    final registerNumber = TextEditingController(text: student?.registerNumber ?? '');
    final department = TextEditingController(text: student?.department ?? '');
    final year = TextEditingController(text: student?.year ?? '');
    final section = TextEditingController(text: student?.section ?? '');
    final gender = TextEditingController(text: student?.gender ?? '');
    final dob = TextEditingController(text: student?.dateOfBirth ?? '');
    final email = TextEditingController(text: student?.email ?? '');
    final phone = TextEditingController(text: student?.phoneNumber ?? '');
    final parentName = TextEditingController(text: student?.parentName ?? '');
    final parentPhone = TextEditingController(text: student?.parentPhone ?? '');
    final address = TextEditingController(text: student?.address ?? '');

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(student == null ? 'Add Student' : 'Edit Student'),
        content: SizedBox(
          width: 620,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _field(name, 'Name'),
                  _field(rollNumber, 'Roll Number'),
                  _field(registerNumber, 'Register Number'),
                  _field(department, 'Department'),
                  _field(year, 'Year'),
                  _field(section, 'Section'),
                  _field(gender, 'Gender'),
                  _field(dob, 'Date of Birth (YYYY-MM-DD)'),
                  _field(email, 'Email', validator: Validators.email),
                  _field(phone, 'Phone Number', validator: Validators.phone10),
                  _field(parentName, 'Parent Name'),
                  _field(
                    parentPhone,
                    'Parent Phone',
                    validator: (value) => Validators.phone10(value, label: 'Parent phone'),
                  ),
                  _field(address, 'Address'),
                ],
              ),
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
    );

    if (save != true || !context.mounted) return;

    final payload = {
      'name': name.text.trim(),
      'rollNumber': rollNumber.text.trim(),
      'registerNumber': registerNumber.text.trim(),
      'department': department.text.trim(),
      'year': year.text.trim(),
      'section': section.text.trim(),
      'gender': gender.text.trim(),
      'dateOfBirth': dob.text.trim(),
      'email': email.text.trim(),
      'phoneNumber': phone.text.trim(),
      'parentName': parentName.text.trim(),
      'parentPhone': parentPhone.text.trim(),
      'address': address.text.trim(),
      'teacherId': teacherId,
    };

    try {
      if (student == null) {
        await provider.addStudent(payload);
      } else {
        await provider.updateStudent(student.id, payload);
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(student == null ? 'Student added' : 'Student updated')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
  }) {
    return SizedBox(
      width: 280,
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        validator: validator ?? (value) => Validators.requiredText(value, label),
      ),
    );
  }
}
