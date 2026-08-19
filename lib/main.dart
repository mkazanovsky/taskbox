import 'package:flutter/material.dart';

import 'ui/home_screen.dart';

void main() {
  runApp(const TaskboxApp());
}

class TaskboxApp extends StatelessWidget {
  const TaskboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taskbox',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const HomeScreen(),
    );
  }
}
