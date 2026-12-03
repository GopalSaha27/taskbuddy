
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource _remoteDataSource;

  TaskRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> addTask(String userId, TaskEntity task) async {
    final taskModel = TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      isCompleted: task.isCompleted,
      createdAt: task.createdAt,
      dueDate: task.dueDate,
      categoryId: task.categoryId,
      groupId: task.groupId,
    );

    await _remoteDataSource.addTask(userId, taskModel);
  }

  @override
  Stream<List<TaskEntity>> getTasks(String userId) {
    return _remoteDataSource.getTasks(userId);
  }

  @override
  Future<TaskEntity?> getTaskById(
    String userId,
    String taskId,
  ) async {
    return _remoteDataSource.getTaskById(userId, taskId);
  }

  @override
  Future<void> updateTask(String userId, TaskEntity task) async {
    final taskModel = TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      isCompleted: task.isCompleted,
      createdAt: task.createdAt,
      dueDate: task.dueDate,
      categoryId: task.categoryId,
      groupId: task.groupId,
    );

    await _remoteDataSource.updateTask(userId, taskModel);
  }

  @override
  Future<void> removeCategoryFromTasks(
    String userId,
    String categoryId,
  ) async {
    await _remoteDataSource.removeCategoryFromTasks(
      userId,
      categoryId,
    );
  }

  @override
  Future<void> deleteTask(String userId, String taskId) async {
    await _remoteDataSource.deleteTask(userId, taskId);
  }

  @override
  Future<void> toggleTaskCompletion(
    String userId,
    String taskId,
    bool isCompleted,
  ) async {
    await _remoteDataSource.toggleTaskCompletion(
      userId,
      taskId,
      isCompleted,
    );
  }
}
