import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:test/test.dart';

void main() {
  test('task json roundtrip', () {
    final t = Task(id: '1', title: 'Test', description: 'desc');
    final json = t.toJson();
    final t2 = Task.fromJson(json);
    expect(t2.id, equals(t.id));
    expect(t2.title, equals(t.title));
    expect(t2.description, equals(t.description));
  });

  test('task manager add/find/remove', () {
    final mgr = TaskManager();
    final t = Task(id: 'a', title: 'FindMe');
    expect(mgr.addTask(t), isTrue);
    final found = mgr.findTasksByTitle('find');
    expect(found.length, equals(1));
    expect(mgr.removeTask('a'), isTrue);
    expect(mgr.findTaskById('a'), isNull);
  });
}
