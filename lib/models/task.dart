import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  const Task({required this.id, required this.title, this.createdAt});

  final String id;
  final String title;
  final DateTime? createdAt;

  factory Task.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final createdAt = data['createdAt'] as Timestamp?;

    return Task(
      id: document.id,
      title: data['title'] as String,
      createdAt: createdAt?.toDate(),
    );
  }
}
