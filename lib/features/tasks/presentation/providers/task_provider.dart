import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository;

  TaskProvider(this._repository);

  List<TaskEntity> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  StreamSubscription<List<TaskEntity>>? _tasksSubscription;

  List<TaskEntity> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Listen to real-time task updates for a user.
  void loadTasks(String userId) {
    _tasksSubscription?.cancel();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _tasksSubscription = _repository.getTasks(userId).listen(
      (tasks) {
        _tasks = tasks;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  // Add a new task.
  Future<void> addTask(
    String userId,
    TaskEntity task,
  ) async {
    try {
      _errorMessage = null;
      await _repository.addTask(userId, task);
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Update an existing task.
  Future<void> updateTask(
    String userId,
    TaskEntity task,
  ) async {
    try {
      _errorMessage = null;
      await _repository.updateTask(userId, task);
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Delete a task.
  Future<void> deleteTask(
    String userId,
    String taskId,
  ) async {
    try {
      _errorMessage = null;
      await _repository.deleteTask(userId, taskId);
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Change task completion status.
  Future<void> toggleTaskCompletion(
    String userId,
    String taskId,
    bool isCompleted,
  ) async {
    try {
      _errorMessage = null;
      await _repository.toggleTaskCompletion(
        userId,
        taskId,
        isCompleted,
      );
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Clear previous error.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }
}
