import 'package:flutter/material.dart';

import '../models/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    required this.task,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8ECEA)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              task.title,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: const Color(0xFF273331), height: 1.35),
            ),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: 'Edit task',
            icon: const Icon(Icons.edit_outlined),
            color: const Color(0xFF7C8785),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete task',
            icon: const Icon(Icons.delete_outline),
            color: const Color(0xFFD85C5C),
          ),
        ],
      ),
    );
  }
}
