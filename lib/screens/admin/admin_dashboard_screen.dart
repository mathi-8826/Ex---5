import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/simple_bar_chart.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final stats = provider.adminStats;

    return RefreshIndicator(
      onRefresh: provider.refreshAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 260,
                child: DashboardCard(
                  title: 'Total Teachers',
                  value: '${stats['totalTeachers']!.toInt()}',
                  icon: Icons.person,
                ),
              ),
              SizedBox(
                width: 260,
                child: DashboardCard(
                  title: 'Total Students',
                  value: '${stats['totalStudents']!.toInt()}',
                  icon: Icons.school,
                ),
              ),
              SizedBox(
                width: 260,
                child: DashboardCard(
                  title: 'Attendance Records',
                  value: '${stats['totalAttendance']!.toInt()}',
                  icon: Icons.fact_check,
                ),
              ),
              SizedBox(
                width: 260,
                child: DashboardCard(
                  title: 'Average Marks',
                  value: '${stats['averageMarks']!.toStringAsFixed(1)}%',
                  icon: Icons.stacked_line_chart,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SimpleBarChart(
            values: {
              'Teachers': stats['totalTeachers']!.toDouble(),
              'Students': stats['totalStudents']!.toDouble(),
              'Attendance': stats['totalAttendance']!.toDouble(),
              'Avg Marks': stats['averageMarks']!.toDouble(),
            },
          ),
        ],
      ),
    );
  }
}
