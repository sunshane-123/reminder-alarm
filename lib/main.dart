import 'package:flutter/material.dart';

void main() {
  runApp(const ReminderAlarmApp());
}

class ReminderAlarmApp extends StatelessWidget {
  const ReminderAlarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reminder Alarm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const TaskHomeScreen(),
    );
  }
}

class AssignmentTask {
  final String id;
  String title;
  String subject;
  String notes;
  DateTime dueDate;
  TimeOfDay reminderTime;
  String priority; // High, Medium, Low
  bool isCompleted;
  bool alarmEnabled;

  AssignmentTask({
    required this.id,
    required this.title,
    required this.subject,
    this.notes = '',
    required this.dueDate,
    required this.reminderTime,
    this.priority = 'Medium',
    this.isCompleted = false,
    this.alarmEnabled = true,
  });
}

class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({super.key});

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  final List<AssignmentTask> _tasks = [
    AssignmentTask(
      id: '1',
      title: 'Submit Final Mobile App APK',
      subject: 'IT / Programming',
      notes: 'Push final revision to GitHub and attach screenshots.',
      dueDate: DateTime.now(),
      reminderTime: const TimeOfDay(hour: 21, minute: 0),
      priority: 'High',
      alarmEnabled: true,
    ),
    AssignmentTask(
      id: '2',
      title: 'Read Chapter 5: Social Mobility',
      subject: 'Sociology',
      notes: 'Summarize key concepts for tomorrow discussion.',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      reminderTime: const TimeOfDay(hour: 16, minute: 30),
      priority: 'Medium',
      alarmEnabled: true,
    ),
    AssignmentTask(
      id: '3',
      title: 'Linear Regression Worksheet',
      subject: 'Mathematics',
      notes: 'Complete exercises 1 to 10.',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      reminderTime: const TimeOfDay(hour: 19, minute: 0),
      priority: 'Low',
      isCompleted: true,
      alarmEnabled: false,
    ),
  ];

  String _selectedFilter = 'All';
  String _searchQuery = '';

  List<AssignmentTask> get _filteredTasks {
    return _tasks.where((task) {
      final matchesFilter = _selectedFilter == 'All' ||
          (_selectedFilter == 'Pending' && !task.isCompleted) ||
          (_selectedFilter == 'Completed' && task.isCompleted);
      final matchesSearch = task.title
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          task.subject.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
  }

  void _triggerTestAlarm(AssignmentTask task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.alarm_on_rounded, color: Color(0xFF2563EB), size: 44),
        title: const Text('Assignment Reminder!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              task.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Subject: ${task.subject}\nScheduled Alarm:${task.reminderTime.format(context)}',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Snooze 10m'),
          ),
          FilledButton(
            onPressed: () {
              setState(() => task.isCompleted = true);
              Navigator.pop(ctx);
            },
            child: const Text('Mark Done'),
          ),
        ],
      ),
    );
  }

  void _openTaskForm({AssignmentTask? existingTask}) {
    final isEditing = existingTask != null;
    final titleController = TextEditingController(text: existingTask?.title ?? '');
    final subjectController = TextEditingController(text: existingTask?.subject ?? '');
    final notesController = TextEditingController(text: existingTask?.notes ?? '');
    DateTime selectedDate = existingTask?.dueDate ?? DateTime.now();
    TimeOfDay selectedTime =
        existingTask?.reminderTime ?? const TimeOfDay(hour: 18, minute: 0);
    String selectedPriority = existingTask?.priority ?? 'Medium';
    bool alarmEnabled = existingTask?.alarmEnabled ?? true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit Assignment' : 'New Assignment Reminder',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Task / Assignment Title *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.assignment_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subjectController,
                  decoration: const InputDecoration(
                    labelText: 'Subject / Course *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.book_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text(
                          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.alarm, size: 18),
                        label: Text(selectedTime.format(ctx)),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setModalState(() => selectedTime = picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Priority:', style: TextStyle(fontWeight: FontWeight.w600)),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'Low', label: Text('Low')),
                        ButtonSegment(value: 'Medium', label: Text('Med')),
                        ButtonSegment(value: 'High', label: Text('High')),
                      ],
                      selected: {selectedPriority},
                      onSelectionChanged: (val) {
                        setModalState(() => selectedPriority = val.first);
                      },
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enable Reminder Alarm'),
                  value: alarmEnabled,
                  onChanged: (val) => setModalState(() => alarmEnabled = val),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () {
                      if (titleController.text.trim().isEmpty ||
                          subjectController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter both Title and Subject.'),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        if (isEditing) {
                          existingTask.title = titleController.text.trim();
                          existingTask.subject = subjectController.text.trim();
                          existingTask.notes = notesController.text.trim();
                          existingTask.dueDate = selectedDate;
                          existingTask.