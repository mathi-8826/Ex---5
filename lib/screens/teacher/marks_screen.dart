import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/mark_record.dart';
import '../../models/student.dart';
import '../../providers/app_provider.dart';
import '../../utils/grade_utils.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/pagination_controls.dart';

class MarksScreen extends StatefulWidget {
  const MarksScreen({super.key});

  @override
  State<MarksScreen> createState() => _MarksScreenState();
}

class _MarksScreenState extends State<MarksScreen> {
  final _searchController = TextEditingController();
  String _subjectFilter = 'All';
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
    final subjects = <String>{'All', ...provider.marks.where((m) => assignedIds.contains(m.studentId)).map((m) => m.subject)};
    final query = _searchController.text.trim().toLowerCase();

    final records = provider.marks.where((record) => assignedIds.contains(record.studentId)).where((record) {
      final searchMatch =
          query.isEmpty ||
          record.studentName.toLowerCase().contains(query) ||
          record.subject.toLowerCase().contains(query) ||
          record.testName.toLowerCase().contains(query);
      final subjectMatch = _subjectFilter == 'All' || record.subject == _subjectFilter;
      return searchMatch && subjectMatch;
    }).toList()
      ..sort((a, b) => b.percentage.compareTo(a.percentage));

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
            children: [
              SizedBox(
                width: 260,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search marks',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              DropdownButton<String>(
                value: _subjectFilter,
                items: subjects
                    .map((subject) => DropdownMenuItem(value: subject, child: Text(subject)))
                    .toList(),
                onChanged: (value) => setState(() => _subjectFilter = value ?? 'All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: pageData.isEmpty
              ? const EmptyState(
                  title: 'No marks records',
                  subtitle: 'Add marks for assigned students.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Student')),
                      DataColumn(label: Text('Subject')),
                      DataColumn(label: Text('Test')),
                      DataColumn(label: Text('Marks')),
                      DataColumn(label: Text('Grade')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: pageData
                        .map(
                          (record) => DataRow(
                            cells: [
                              DataCell(Text(record.studentName)),
                              DataCell(Text(record.subject)),
                              DataCell(Text(record.testName)),
                              DataCell(
                                Text(
                                  '${record.marksObtained.toStringAsFixed(1)}/${record.maximumMarks.toStringAsFixed(1)}',
                                ),
                              ),
                              DataCell(Text('${record.grade} (${record.percentage.toStringAsFixed(1)}%)')),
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
                label: const Text('Add Marks'),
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

  Future<void> _delete(BuildContext context, AppProvider provider, MarkRecord record) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Marks'),
        content: const Text('Delete selected marks record?'),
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
      await provider.deleteMark(record.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marks deleted')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _openForm(
    BuildContext context,
    AppProvider provider,
    MarkRecord? record,
    List<Student> students,
  ) async {
    final teacherId = provider.activeTeacherId;
    if (teacherId == null || students.isEmpty) return;

    final formKey = GlobalKey<FormState>();
    String selectedStudentId = record?.studentId ?? students.first.id;
    final subject = TextEditingController(text: record?.subject ?? '');
    final testName = TextEditingController(text: record?.testName ?? '');
    final marksObtained = TextEditingController(
      text: record == null ? '' : record.marksObtained.toString(),
    );
    final maximumMarks = TextEditingController(
      text: record == null ? '' : record.maximumMarks.toString(),
    );
    final remarks = TextEditingController(text: record?.remarks ?? '');

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          final obtained = double.tryParse(marksObtained.text) ?? 0;
          final max = double.tryParse(maximumMarks.text) ?? 0;
          final percentage = GradeUtils.percentage(marksObtained: obtained, maximumMarks: max);
          final grade = GradeUtils.gradeFromPercentage(percentage);

          return AlertDialog(
            title: Text(record == null ? 'Add Marks' : 'Edit Marks'),
            content: SizedBox(
              width: 500,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: selectedStudentId,
                        items: students
                            .map((student) => DropdownMenuItem(value: student.id, child: Text(student.name)))
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setStateDialog(() {
                            selectedStudentId = value;
                          });
                        },
                        decoration: const InputDecoration(labelText: 'Student'),
                      ),
                      _field(subject, 'Subject'),
                      _field(testName, 'Test Name'),
                      _field(
                        marksObtained,
                        'Marks Obtained',
                        validator: (value) => Validators.positiveNumber(value, 'Marks obtained'),
                        onChanged: (_) => setStateDialog(() {}),
                      ),
                      _field(
                        maximumMarks,
                        'Maximum Marks',
                        validator: (value) => Validators.positiveNumber(value, 'Maximum marks'),
                        onChanged: (_) => setStateDialog(() {}),
                      ),
                      _field(remarks, 'Remarks', required: false),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Percentage: ${percentage.toStringAsFixed(1)}% | Grade: $grade',
                        ),
                      ),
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
      ),
    );

    if (save != true || !context.mounted) return;
    final payload = {
      'studentId': selectedStudentId,
      'teacherId': teacherId,
      'subject': subject.text.trim(),
      'testName': testName.text.trim(),
      'marksObtained': double.parse(marksObtained.text.trim()),
      'maximumMarks': double.parse(maximumMarks.text.trim()),
      'remarks': remarks.text.trim(),
    };

    try {
      if (record == null) {
        await provider.addMark(payload);
      } else {
        await provider.updateMark(record.id, payload);
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(record == null ? 'Marks added' : 'Marks updated')),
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
    bool required = true,
    ValueChanged<String>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextFormField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(labelText: label),
        validator: validator ??
            (required ? (value) => Validators.requiredText(value, label) : null),
      ),
    );
  }
}
