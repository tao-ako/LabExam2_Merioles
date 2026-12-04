import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_service.dart';
import '../utils/task_input.dart';
import '../widgets/edit_task_dialog.dart';
import '../widgets/task_tile.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TaskService _taskService = TaskService();
  final TextEditingController _taskController = TextEditingController();
  late final Stream<List<Task>> _tasksStream;
  bool _isAddingTask = false;

  @override
  void initState() {
    super.initState();
    _tasksStream = _taskService.watchTasks();
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    if (_isAddingTask) return;
    final title = normalizeTaskTitle(_taskController.text);
    if (title == null) {
      _showMessage('Enter a task before adding it.');
      return;
    }

    setState(() => _isAddingTask = true);
    try {
      await _taskService.addTask(title);
      if (mounted) _taskController.clear();
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _isAddingTask = false);
    }
  }

  Future<void> _editTask(Task task) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => EditTaskDialog(initialTitle: task.title),
    );
    if (!mounted || title == null) return;

    try {
      await _taskService.updateTask(task.id, title);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _confirmDelete(Task task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('“${task.title}” will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD85C5C),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await _taskService.deleteTask(task.id);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  void _showError(Object error) {
    final message = error is FirebaseException
        ? error.message ?? error.code
        : error.toString();

    _showMessage('Could not complete the task action: $message');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'LabExam2_Merioles',
      applicationVersion: '1.0.0',
      children: const [Text('A simple to-do list powered by Cloud Firestore.')],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'LabExam2_Merioles',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More options',
            onSelected: (value) {
              if (value == 'about') _showAbout();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'about', child: Text('About')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _taskController,
                          enabled: !_isAddingTask,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addTask(),
                          decoration: const InputDecoration(
                            hintText: 'Add a new task...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: FilledButton(
                          onPressed: _isAddingTask ? null : _addTask,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF176B67),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isAddingTask
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.add, size: 28),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  StreamBuilder<List<Task>>(
                    stream: _tasksStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Expanded(
                          child: _StatusMessage(
                            icon: Icons.cloud_off_outlined,
                            message: 'Could not load tasks.\n${snapshot.error}',
                          ),
                        );
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Expanded(
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final tasks = snapshot.data ?? const <Task>[];
                      if (tasks.isEmpty) {
                        return const Expanded(
                          child: _StatusMessage(
                            icon: Icons.check_circle_outline,
                            message: 'No tasks yet\nAdd your first task above.',
                          ),
                        );
                      }

                      return Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Your tasks',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF33403E),
                                        ),
                                  ),
                                  Text(
                                    '${tasks.length}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: const Color(0xFF66716F),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                itemCount: tasks.length,
                                itemBuilder: (context, index) {
                                  final task = tasks[index];
                                  return TaskTile(
                                    task: task,
                                    onEdit: () => _editTask(task),
                                    onDelete: () => _confirmDelete(task),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: const Color(0xFF8A9693)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: const Color(0xFF73807D), height: 1.5),
          ),
        ],
      ),
    );
  }
}
