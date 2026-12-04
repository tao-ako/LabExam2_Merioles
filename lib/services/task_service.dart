import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';

class TaskService {
  TaskService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');

  Stream<List<Task>> watchTasks() {
    return _tasks
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(Task.fromFirestore).toList(growable: false),
        );
  }

  Future<void> addTask(String title) async {
    await _tasks.add({
      'title': title.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask(String id, String title) async {
    await _tasks.doc(id).update({'title': title.trim()});
  }

  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();
  }
}
