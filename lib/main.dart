import 'package:flutter/material.dart';
import 'task.dart';
import 'new_task_screen.dart';
import 'task.png';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SimpleTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 1. Custom theme colours instead of Flutter defaults
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00695C), // Teal
          primary: const Color(0xFF00695C),
          secondary: const Color(0xFFFF8F00), // Amber
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF00695C),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
        // 2. Custom button style
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00695C),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> _tasks = [];

  Future<void> _openNewTaskScreen() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => const NewTaskScreen()),
    );

    if (result != null) {
      setState(() {
        _tasks.add(result);
      });
    }
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${_tasks[index].title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _tasks.removeAt(index);
              });
              Navigator.pop(ctx);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SimpleTask'),
      ),
      body: _tasks.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/task.png',
              width: 140,
              height: 140,
            ),
            const SizedBox(height: 16),
            const Text(
              'No tasks here.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return Card(
            color: task.colour,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              title: Text(
                task.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              subtitle: task.deadline.isNotEmpty
                  ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Due: ${task.deadline}',
                  style: const TextStyle(color: Colors.black87),
                ),
              )
                  : null,
              onLongPress: () => _confirmDelete(index),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openNewTaskScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}