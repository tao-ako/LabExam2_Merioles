import 'package:flutter/material.dart';

import '../utils/task_input.dart';

class EditTaskDialog extends StatefulWidget {
  const EditTaskDialog({required this.initialTitle, super.key});

  final String initialTitle;

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final title = normalizeTaskTitle(_controller.text);
    if (title == null) {
      setState(() => _errorMessage = 'Task cannot be empty.');
      return;
    }

    Navigator.of(context).pop(title);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit task'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          hintText: 'Task description',
          errorText: _errorMessage,
        ),
        onChanged: (value) {
          if (_errorMessage != null && normalizeTaskTitle(value) != null) {
            setState(() => _errorMessage = null);
          }
        },
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
