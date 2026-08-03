import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'screens/app_shell_screen.dart';

void main() {
  runApp(const StudentManagementSystemApp());
}

class StudentManagementSystemApp extends StatelessWidget {
  const StudentManagementSystemApp({
    super.key,
    this.provider,
    this.autoInitialize = true,
  });

  final AppProvider? provider;
  final bool autoInitialize;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final appProvider = provider ?? AppProvider();
        if (autoInitialize) {
          unawaited(appProvider.initialize());
        }
        return appProvider;
      },
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Student Management System',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        ),
        home: const AppShellScreen(),
      ),
    );
  }
}
