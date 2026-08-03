import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/empty_state.dart';
import 'admin/admin_dashboard_screen.dart';
import 'admin/assign_students_screen.dart';
import 'admin/teacher_management_screen.dart';
import 'teacher/attendance_screen.dart';
import 'teacher/marks_screen.dart';
import 'teacher/student_management_screen.dart';
import 'teacher/teacher_dashboard_screen.dart';

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key});

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  int _adminIndex = 0;
  int _teacherIndex = 0;

  final _adminItems = const [
    (label: 'Dashboard', icon: Icons.dashboard_outlined),
    (label: 'Manage Teachers', icon: Icons.people_alt_outlined),
    (label: 'Assign Students', icon: Icons.assignment_ind_outlined),
  ];

  final _teacherItems = const [
    (label: 'Dashboard', icon: Icons.analytics_outlined),
    (label: 'Students', icon: Icons.school_outlined),
    (label: 'Attendance', icon: Icons.fact_check_outlined),
    (label: 'Marks', icon: Icons.grading_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isAdmin = provider.role == UserRole.admin;
    final items = isAdmin ? _adminItems : _teacherItems;
    final selectedIndex = isAdmin ? _adminIndex : _teacherIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text(items[selectedIndex].label),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButton<UserRole>(
              value: provider.role,
              items: const [
                DropdownMenuItem(value: UserRole.admin, child: Text('Admin')),
                DropdownMenuItem(value: UserRole.teacher, child: Text('Teacher')),
              ],
              onChanged: (role) {
                if (role != null) {
                  provider.setRole(role);
                }
              },
            ),
          ),
          if (!isAdmin)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: DropdownButton<String>(
                value: provider.activeTeacherId,
                hint: const Text('Teacher'),
                items: provider.teachers
                    .map(
                      (teacher) => DropdownMenuItem(
                        value: teacher.id,
                        child: Text(teacher.fullName),
                      ),
                    )
                    .toList(),
                onChanged: provider.teachers.isEmpty
                    ? null
                    : (value) => provider.setActiveTeacher(value),
              ),
            ),
          IconButton(
            onPressed: provider.refreshAll,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
        bottom: provider.loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Student Management',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            ...List.generate(items.length, (index) {
              return ListTile(
                leading: Icon(items[index].icon),
                title: Text(items[index].label),
                selected: selectedIndex == index,
                onTap: () {
                  Navigator.of(context).pop();
                  setState(() {
                    if (isAdmin) {
                      _adminIndex = index;
                    } else {
                      _teacherIndex = index;
                    }
                  });
                },
              );
            }),
          ],
        ),
      ),
      body: _buildBody(provider, selectedIndex),
      floatingActionButton: _buildFab(provider, selectedIndex),
    );
  }

  Widget _buildBody(AppProvider provider, int selectedIndex) {
    if (provider.error != null && provider.teachers.isEmpty && provider.students.isEmpty) {
      return EmptyState(
        title: 'Failed to load data',
        subtitle: provider.error!,
      );
    }

    if (provider.role == UserRole.admin) {
      switch (selectedIndex) {
        case 0:
          return const AdminDashboardScreen();
        case 1:
          return const TeacherManagementScreen();
        case 2:
          return const AssignStudentsScreen();
        default:
          return const SizedBox.shrink();
      }
    }

    switch (selectedIndex) {
      case 0:
        return const TeacherDashboardScreen();
      case 1:
        return const StudentManagementScreen();
      case 2:
        return const AttendanceScreen();
      case 3:
        return const MarksScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget? _buildFab(AppProvider provider, int selectedIndex) {
    if (provider.role == UserRole.admin && selectedIndex == 0) {
      return FloatingActionButton.extended(
        onPressed: provider.refreshAll,
        icon: const Icon(Icons.sync),
        label: const Text('Sync Data'),
      );
    }
    if (provider.role == UserRole.teacher && selectedIndex == 0) {
      return FloatingActionButton.extended(
        onPressed: provider.refreshAll,
        icon: const Icon(Icons.refresh),
        label: const Text('Refresh'),
      );
    }
    return null;
  }
}
