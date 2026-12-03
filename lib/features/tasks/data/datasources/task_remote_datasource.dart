
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';

class TaskRemoteDataSource {
  final FirebaseFirestore _firestore;

  TaskRemoteDataSource(this._firestore);

  // Reference to a user's tasks collection.
  CollectionReference<Map<String, dynamic>> _tasksCollection(
    String userId,
  ) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('tasks');
  }

  // Add a new task.
  Future<void> addTask(
    String userId,
    TaskModel task,
  ) async {
    await _tasksCollection(userId)
        .doc(task.id)
        .set(task.toFirestore());
  }

  // Get real-time updates of all tasks.
  Stream<List<TaskModel>> getTasks(String userId) {
    return _tasksCollection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromFirestore(
          id: doc.id,
          data: doc.data(),
        );
      }).toList();
    });
  }

  // Get a single task by ID.
  Future<TaskModel?> getTaskById(
    String userId,
    String taskId,
  ) async {
    final document = await _tasksCollection(userId)
        .doc(taskId)
        .get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return TaskModel.fromFirestore(
      id: document.id,
      data: document.data()!,
    );
  }

  // Update an existing task.
  Future<void> updateTask(
    String userId,
    TaskModel task,
  ) async {
    await _tasksCollection(userId)
        .doc(task.id)
        .update(task.toFirestore());
  }

  // Remove category reference from related tasks.
  Future<void> removeCategoryFromTasks(
    String userId,
    String categoryId,
  ) async {
    final tasksSnapshot = await _tasksCollection(userId)
        .where('categoryId', isEqualTo: categoryId)
        .get();

    const batchLimit = 450;

    for (var i = 0;
        i < tasksSnapshot.docs.length;
        i += batchLimit) {
      final batch = _firestore.batch();

      final end = (i + batchLimit < tasksSnapshot.docs.length)
          ? i + batchLimit
          : tasksSnapshot.docs.length;

      for (final taskDoc in tasksSnapshot.docs.sublist(i, end)) {
        batch.update(taskDoc.reference, {
          'categoryId': null,
        });
      }

      await batch.commit();
    }
  }

  // Delete a task.
  Future<void> deleteTask(
    String userId,
    String taskId,
  ) async {
    await _tasksCollection(userId)
        .doc(taskId)
        .delete();
  }

  // Update task completion status.
  Future<void> toggleTaskCompletion(
    String userId,
    String taskId,
    bool isCompleted,
  ) async {
    await _tasksCollection(userId)
        .doc(taskId)
        .update({
      'isCompleted': isCompleted,
    });
  }
}
