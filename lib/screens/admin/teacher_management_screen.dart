import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/teacher.dart';
import '../../providers/app_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/pagination_controls.dart';

class TeacherManagementScreen extends StatefulWidget {
  const TeacherManagementScreen({super.key});

  @override
  State<TeacherManagementScreen> createState() => _TeacherManagementScreenState();
}

class _TeacherManagementScreenState extends State<TeacherManagementScreen> {
  final _searchController = TextEditingController();
  String _departmentFilter = 'All';
  int _page = 1;
  final int _pageSize = 6;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final teachers = provider.teachers;
    final departments = <String>{'All', ...teachers.map((e) => e.department)};
    final query = _searchController.text.trim().toLowerCase();

    final filtered = teachers.where((teacher) {
      final searchMatch =
          query.isEmpty ||
          teacher.fullName.toLowerCase().contains(query) ||
          teacher.email.toLowerCase().contains(query) ||
          teacher.subject.toLowerCase().contains(query);
      final depMatch = _departmentFilter == 'All' || teacher.department == _departmentFilter;
      return searchMatch && depMatch;
    }).toList()
      ..sort((a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));

    final totalPages = filtered.isEmpty ? 1 : (filtered.length / _pageSize).ceil();
    if (_page > totalPages) _page = totalPages;
    final start = (_page - 1) * _pageSize;
    final end = (start + _pageSize).clamp(0, filtered.length);
    final pageData = filtered.sublist(start, end);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search teachers',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _departmentFilter,
                items: departments
                    .map((dep) => DropdownMenuItem(value: dep, child: Text(dep)))
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _departmentFilter = value;
                    _page = 1;
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: pageData.isEmpty
              ? const EmptyState(
                  title: 'No teachers found',
                  subtitle: 'Try changing your search or add a new teacher.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Subject')),
                      DataColumn(label: Text('Department')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: pageData
                        .map(
                          (teacher) => DataRow(
                            cells: [
                              DataCell(Text(teacher.id)),
                              DataCell(Text(teacher.fullName)),
                              DataCell(Text(teacher.email)),
                              DataCell(Text(teacher.subject)),
                              DataCell(Text(teacher.department)),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => _openTeacherForm(context, provider, teacher),
                                      icon: const Icon(Icons.edit),
                                    ),
                                    IconButton(
                                      onPressed: () => _confirmDelete(context, provider, teacher),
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
                onPressed: () => _openTeacherForm(context, provider, null),
                icon: const Icon(Icons.add),
                label: const Text('Add Teacher'),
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

  Future<void> _confirmDelete(
    BuildContext context,
    AppProvider provider,
    Teacher teacher,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Teacher'),
        content: Text('Delete ${teacher.fullName}?'),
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
      await provider.deleteTeacher(teacher.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teacher deleted')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _openTeacherForm(
    BuildContext context,
    AppProvider provider,
    Teacher? teacher,
  ) async {
    final formKey = GlobalKey<FormState>();
    final fullName = TextEditingController(text: teacher?.fullName ?? '');
    final email = TextEditingController(text: teacher?.email ?? '');
    final phone = TextEditingController(text: teacher?.phoneNumber ?? '');
    final subject = TextEditingController(text: teacher?.subject ?? '');
    final department = TextEditingController(text: teacher?.department ?? '');
    final qualification = TextEditingController(text: teacher?.qualification ?? '');
    final experience = TextEditingController(text: teacher?.experience ?? '');
    final gender = TextEditingController(text: teacher?.gender ?? '');
    final address = TextEditingController(text: teacher?.address ?? '');

    final save = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(teacher == null ? 'Add Teacher' : 'Edit Teacher'),
          content: SizedBox(
            width: 520,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _field(fullName, 'Full Name'),
                    _field(email, 'Email', validator: Validators.email),
                    _field(phone, 'Phone Number', validator: Validators.phone10),
                    _field(subject, 'Subject'),
                    _field(department, 'Department'),
                    _field(qualification, 'Qualification'),
                    _field(experience, 'Experience'),
                    _field(gender, 'Gender'),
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
        );
      },
    );

    if (save != true || !context.mounted) return;

    final payload = {
      'fullName': fullName.text.trim(),
      'email': email.text.trim(),
      'phoneNumber': phone.text.trim(),
      'subject': subject.text.trim(),
      'department': department.text.trim(),
      'qualification': qualification.text.trim(),
      'experience': experience.text.trim(),
      'gender': gender.text.trim(),
      'address': address.text.trim(),
    };

    try {
      if (teacher == null) {
        await provider.addTeacher(payload);
      } else {
        await provider.updateTeacher(teacher.id, payload);
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(teacher == null ? 'Teacher added' : 'Teacher updated')),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        validator: validator ?? (value) => Validators.requiredText(value, label),
      ),
    );
  }
}
