
import '../entities/task_entity.dart';

abstract class TaskRepository {
  // Create a new task.
  Future<void> addTask(String userId, TaskEntity task);

  // Listen to all tasks of a user.
  Stream<List<TaskEntity>> getTasks(String userId);

  // Get a single task by its ID.
  Future<TaskEntity?> getTaskById(
    String userId,
    String taskId,
  );

  // Update an existing task.
  Future<void> updateTask(String userId, TaskEntity task);

  // Remove category reference from related tasks.
  Future<void> removeCategoryFromTasks(
    String userId,
    String categoryId,
  );

  // Delete a task.
  Future<void> deleteTask(String userId, String taskId);

  // Change task completion status.
  Future<void> toggleTaskCompletion(
    String userId,
    String taskId,
    bool isCompleted,
  );
}
