import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/simple_bar_chart.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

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

    final stats = provider.teacherStats(teacherId);
    final activities = provider.teacherActivities(teacherId);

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
                width: 250,
                child: DashboardCard(
                  title: 'Assigned Students',
                  value: '${stats['studentCount']!.toInt()}',
                  icon: Icons.school,
                ),
              ),
              SizedBox(
                width: 250,
                child: DashboardCard(
                  title: 'Today\'s Attendance',
                  value: '${stats['todaysAttendance']!.toInt()}',
                  icon: Icons.today,
                ),
              ),
              SizedBox(
                width: 250,
                child: DashboardCard(
                  title: 'Attendance %',
                  value: '${stats['attendancePercent']!.toStringAsFixed(1)}%',
                  icon: Icons.percent,
                ),
              ),
              SizedBox(
                width: 250,
                child: DashboardCard(
                  title: 'Average Marks',
                  value: '${stats['averageMarks']!.toStringAsFixed(1)}%',
                  icon: Icons.auto_graph,
                ),
              ),
              SizedBox(
                width: 250,
                child: DashboardCard(
                  title: 'Highest Mark',
                  value: '${stats['highestMark']!.toStringAsFixed(1)}',
                  icon: Icons.arrow_upward,
                ),
              ),
              SizedBox(
                width: 250,
                child: DashboardCard(
                  title: 'Lowest Mark',
                  value: '${stats['lowestMark']!.toStringAsFixed(1)}',
                  icon: Icons.arrow_downward,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SimpleBarChart(
            values: {
              'Attendance %': stats['attendancePercent']!.toDouble(),
              'Average Marks': stats['averageMarks']!.toDouble(),
              'Highest Mark': stats['highestMark']!.toDouble(),
              'Lowest Mark': stats['lowestMark']!.toDouble(),
            },
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent Activities', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (activities.isEmpty)
                    const Text('No recent activity')
                  else
                    ...activities.map(
                      (activity) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.bolt),
                        title: Text(activity),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
