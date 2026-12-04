import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labexam2_todo/models/task.dart';
import 'package:labexam2_todo/utils/task_input.dart';
import 'package:labexam2_todo/widgets/edit_task_dialog.dart';
import 'package:labexam2_todo/widgets/task_tile.dart';

void main() {
  group('normalizeTaskTitle', () {
    test('rejects empty and whitespace-only input', () {
      expect(normalizeTaskTitle(''), isNull);
      expect(normalizeTaskTitle(' \t\n '), isNull);
    });

    test('trims surrounding whitespace', () {
      expect(normalizeTaskTitle('  Review notes  '), 'Review notes');
    });
  });

  testWidgets('edit dialog validates input and returns the trimmed title', (
    tester,
  ) async {
    String? savedTitle;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                savedTitle = await showDialog<String>(
                  context: context,
                  builder: (_) =>
                      const EditTaskDialog(initialTitle: 'Original task'),
                );
              },
              child: const Text('Open edit dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open edit dialog'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Task cannot be empty.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Updated task  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(savedTitle, 'Updated task');
    expect(tester.takeException(), isNull);
  });

  testWidgets('task tile displays its title and calls its actions', (
    tester,
  ) async {
    var editCalled = false;
    var deleteCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskTile(
            task: const Task(id: 'task-1', title: 'Review notes'),
            onEdit: () => editCalled = true,
            onDelete: () => deleteCalled = true,
          ),
        ),
      ),
    );

    expect(find.text('Review notes'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit task'));
    await tester.tap(find.byTooltip('Delete task'));

    expect(editCalled, isTrue);
    expect(deleteCalled, isTrue);
  });
}
