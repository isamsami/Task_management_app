import 'package:flutter/material.dart';
import 'task.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _descController = TextEditingController();

  String? _titleError;
  Color _selectedColour = const Color(0xFFFFF59D); // Soft Yellow default

  // Four distinct pastel/card colours to choose from (requirement: at least 3)
  final _colourOptions = [
  {'name': 'Yellow', 'color': const Color(0xFFFFF59D)},
  {'name': 'Orange', 'color': const Color(0xFFFFCC80)},
  {'name': 'Blue', 'color': const Color(0xFF90CAF9)},
  {'name': 'Green', 'color': const Color(0xFFA5D6A7)},
  ];
  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      final formatted =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {
        _dateController.text = formatted;
      });
    }
  }

  void _saveTask() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() {
        _titleError = 'Title is required';
      });
      return;
    }

    final newTask = Task(
      title: title,
      deadline: _dateController.text.trim(),
      description: _descController.text.trim(),
      colour: _selectedColour,
    );

    // Return the created Task to the Home screen
    Navigator.pop(context, newTask);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Task Title',
                border: const OutlineInputBorder(),
                errorText: _titleError,
              ),
              onChanged: (_) {
                if (_titleError != null) {
                  setState(() => _titleError = null);
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dateController,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Deadline',
                hintText: 'Tap to choose a date',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Task Colour',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              children: _colourOptions.map((option) {
                final Color color = option['color'] as Color;
                final String name = option['name'] as String;
                final bool isSelected = _selectedColour == color;

                return ChoiceChip(
                  label: Text(name),
                  selected: isSelected,
                  selectedColor: color,
                  backgroundColor: color.withValues(alpha: 0.45),
                  side: BorderSide(
                    color: isSelected ? Colors.black87 : Colors.transparent,
                    width: 2,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedColour = color;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _saveTask,
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}