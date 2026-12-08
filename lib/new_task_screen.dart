import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'task.dart';
import 'database_helper.dart';

class NewTaskScreen extends StatefulWidget {
  final Task? existingTask;

  const NewTaskScreen({super.key, this.existingTask});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _descController = TextEditingController();
  final _picker = ImagePicker();

  String? _titleError;
  Color _selectedColour = const Color(0xFFFFF59D);
  String? _imagePath;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  DateTime _lastTiltTime = DateTime.fromMillisecondsSinceEpoch(0);

  final _colourOptions = [
    {'name': 'Yellow', 'color': const Color(0xFFFFF59D)},
    {'name': 'Orange', 'color': const Color(0xFFFFCC80)},
    {'name': 'Blue', 'color': const Color(0xFF90CAF9)},
    {'name': 'Green', 'color': const Color(0xFFA5D6A7)},
  ];

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final t = widget.existingTask!;
      _titleController.text = t.title;
      _dateController.text = t.deadline;
      _descController.text = t.description;
      _selectedColour = t.colour;
      _imagePath = t.img;
    }

    // Sensor 1: Accelerometer tilt left (x > 6.5) resets form inputs
    _accelSub = accelerometerEventStream().listen((event) {
      if (event.x > 6.5 &&
          DateTime.now().difference(_lastTiltTime).inSeconds >= 2) {
        _lastTiltTime = DateTime.now();
        if (!mounted) return;
        setState(() {
          _titleController.clear();
          _dateController.clear();
          _descController.clear();
          _imagePath = null;
          _titleError = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tilt detected: Form cleared')),
        );
      }
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _titleController.dispose();
    _dateController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _imagePath = picked.path;
      });
    }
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

  Future<void> _saveTask() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() {
        _titleError = 'Title is required';
      });
      return;
    }

    final task = Task(
      id: widget.existingTask?.id,
      title: title,
      deadline: _dateController.text.trim(),
      description: _descController.text.trim(),
      colour: _selectedColour,
      img: _imagePath,
    );

    if (_isEditing) {
      await DatabaseHelper.instance.updateTask(task);
    } else {
      await DatabaseHelper.instance.insertTask(task);
    }

    if (mounted) Navigator.pop(context, true);
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${widget.existingTask!.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await DatabaseHelper.instance
                  .deleteTask(widget.existingTask!.id!);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) Navigator.pop(context, true);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'New Task'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _confirmDelete,
            ),
        ],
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
                if (_titleError != null) setState(() => _titleError = null);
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
              'Task Photo (Optional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
            if (_imagePath != null && File(_imagePath!).existsSync()) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_imagePath!),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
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
                  onSelected: (_) => setState(() => _selectedColour = color),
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