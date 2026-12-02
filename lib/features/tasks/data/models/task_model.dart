
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    super.description,
    super.isCompleted,
    required super.createdAt,
    super.dueDate,
    super.categoryId,
    super.groupId,
  });

  // Converts Firestore data into TaskModel.
  factory TaskModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return TaskModel(
      id: id,
      title: data['title'] as String,
      description: data['description'] as String?,
      isCompleted: data['isCompleted'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
      categoryId: data['categoryId'] as String?,
      groupId: data['groupId'] as String?,
    );
  }

  // Converts TaskModel into Firestore-compatible data.
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'dueDate': dueDate == null
          ? null
          : Timestamp.fromDate(dueDate!),
      'categoryId': categoryId,
      'groupId': groupId,
    };
  }

  // Converts TaskModel into TaskEntity.
  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      createdAt: createdAt,
      dueDate: dueDate,
      categoryId: categoryId,
      groupId: groupId,
    );
  }
}
