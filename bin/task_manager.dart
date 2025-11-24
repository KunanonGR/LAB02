import 'dart:io';

import 'package:task_manager/storage.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';

// Main entry point for Task Manager application
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  print('Dart version: ${getDartVersion()}');
  await runApp();
}

// Returns Dart runtime version information
String getDartVersion() {
  return 'Dart ${Platform.version.split(' ')[0]}';
}

// Main application logic
Future<void> runApp() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');
  // Try loading existing tasks
  print('\n--- Loading Tasks ---');
  final loadedTasks = await storage.loadTasks();
  if (loadedTasks.isNotEmpty) {
    manager.setTasks(loadedTasks);
  }
  // Enter main menu loop (numbered options like screenshot)
  while (true) {
    // Print header and stats
    final stats = manager.getTaskStats();
    print('\n┌────────────────────────────────────────────┐');
    print('│        TASK MANAGER - MAIN MENU            │');
    print('└────────────────────────────────────────────┘');
    print('\n📊 Stats: ${stats['total']} total | ${stats['pending']} pending | ${stats['completed']} completed\n');

    print('1. ➕ Create New Task');
    print('2. 📋 Read/View All Tasks');
    print('3. ✏️  Update Task');
    print('4. 🗑️  Delete Task');
    print('5. ✅ Complete Task');
    print('6. 🔍 Search Task by ID');
    print('7. 💾 Save Tasks');
    print('0. ❎ Exit');
    print('-' * 40);
    stdout.write('Choose option: ');

    final choice = stdin.readLineSync()?.trim() ?? '';
    switch (choice) {
      case '1':
        await _createTask(manager);
        break;
      case '2':
        _printAllTasks(manager);
        break;
      case '3':
        await _updateTask(manager);
        break;
      case '4':
        await _deleteTask(manager);
        break;
      case '5':
        await _completeTask(manager);
        break;
      case '6':
        _searchById(manager);
        break;
      case '7':
        final ok = await storage.saveTasks(manager.allTasks);
        print(ok ? 'Saved to ${storage.filePath}' : 'Save failed');
        break;
      case '0':
        print('Goodbye!');
        return;
      default:
        print('Invalid option');
    }
  }
}

// Helper: create task interactively
Future<void> _createTask(TaskManager manager) async {
  stdout.write('Title: ');
  final title = stdin.readLineSync() ?? '';
  stdout.write('Description (optional): ');
  final desc = stdin.readLineSync() ?? '';
  stdout.write('Due date (YYYY-MM-DD) or empty: ');
  final dueInput = stdin.readLineSync();
  DateTime? due;
  if (dueInput != null && dueInput.trim().isNotEmpty) {
    due = DateTime.tryParse(dueInput.trim());
    if (due == null) print('Invalid date format, ignoring due date.');
  }
  final id = DateTime.now().millisecondsSinceEpoch.toString();
  final task = Task(id: id, title: title, description: desc, dueDate: due);
  final ok = manager.addTask(task);
  print(ok ? 'Added task $id' : 'Failed to add task (id exists)');
}

// Helper: print all tasks
void _printAllTasks(TaskManager manager) {
  final tasks = manager.allTasks;
  if (tasks.isEmpty) {
    print('No tasks');
    return;
  }
  for (var t in tasks) {
    print('${t.id} - ${t.title} - ${t.isCompleted ? 'Done' : 'Pending'}');
  }
}

// Helper: update task
Future<void> _updateTask(TaskManager manager) async {
  stdout.write('Task id: ');
  final id = stdin.readLineSync() ?? '';
  final task = manager.findTaskById(id);
  if (task == null) {
    print('Task not found');
    return;
  }
  stdout.write('New title (leave empty to keep): ');
  final newTitle = stdin.readLineSync();
  stdout.write('New description (leave empty to keep): ');
  final newDesc = stdin.readLineSync();
  stdout.write('New due date (YYYY-MM-DD) or empty to keep/clear: ');
  final newDue = stdin.readLineSync();
  DateTime? due;
  if (newDue != null && newDue.trim().isNotEmpty) {
    due = DateTime.tryParse(newDue.trim());
    if (due == null) print('Invalid date format, keeping previous due date.');
  }
  stdout.write('Mark completed? (y/N): ');
  final comp = stdin.readLineSync();
  final completed = (comp != null && comp.toLowerCase() == 'y') ? true : null;

  final ok = manager.updateTask(id,
      title: (newTitle != null && newTitle.isNotEmpty) ? newTitle : null,
      description: (newDesc != null && newDesc.isNotEmpty) ? newDesc : null,
      dueDate: due,
      isCompleted: completed);
  print(ok ? 'Task updated' : 'Failed to update task');
}

// Helper: delete task
Future<void> _deleteTask(TaskManager manager) async {
  stdout.write('Task id: ');
  final id = stdin.readLineSync() ?? '';
  final ok = manager.removeTask(id);
  print(ok ? 'Deleted' : 'Task not found');
}

// Helper: complete task
Future<void> _completeTask(TaskManager manager) async {
  stdout.write('Task id: ');
  final id = stdin.readLineSync() ?? '';
  final ok = manager.updateTask(id, isCompleted: true);
  print(ok ? 'Task marked completed' : 'Task not found');
}

// Helper: search by ID
void _searchById(TaskManager manager) {
  stdout.write('Task id: ');
  final id = stdin.readLineSync() ?? '';
  final t = manager.findTaskById(id);
  if (t == null) {
    print('Task not found');
  } else {
    print('${t.id} - ${t.title} - ${t.description} - ${t.isCompleted ? 'Done' : 'Pending'}');
  }
}
