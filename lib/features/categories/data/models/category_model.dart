import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.color,
    required super.createdAt,
  });

  // Firestore data -> CategoryModel
  factory CategoryModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return CategoryModel(
      id: id,
      name: data['name'] as String,
      color: data['color'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // CategoryModel -> Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'color': color,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // CategoryModel -> CategoryEntity
  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      color: color,
      createdAt: createdAt,
    );
  }
}
