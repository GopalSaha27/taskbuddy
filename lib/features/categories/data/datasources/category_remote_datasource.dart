import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';

class CategoryRemoteDataSource {
  final FirebaseFirestore _firestore;

  CategoryRemoteDataSource(this._firestore);

  // Get the current user's categories collection.
  CollectionReference<Map<String, dynamic>> _categoriesCollection(
    String userId,
  ) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('categories');
  }

  // Create a new category.
  Future<void> addCategory(
    String userId,
    CategoryModel category,
  ) async {
    await _categoriesCollection(userId)
        .doc(category.id)
        .set(category.toFirestore());
  }

  // Get all categories in real time.
  Stream<List<CategoryModel>> getCategories(String userId) {
    return _categoriesCollection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CategoryModel.fromFirestore(
          id: doc.id,
          data: doc.data(),
        );
      }).toList();
    });
  }

  // Get a single category by ID.
  Future<CategoryModel?> getCategoryById(
    String userId,
    String categoryId,
  ) async {
    final document = await _categoriesCollection(userId)
        .doc(categoryId)
        .get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return CategoryModel.fromFirestore(
      id: document.id,
      data: document.data()!,
    );
  }

  // Update an existing category.
  Future<void> updateCategory(
    String userId,
    CategoryModel category,
  ) async {
    await _categoriesCollection(userId)
        .doc(category.id)
        .update(category.toFirestore());
  }

  // Delete a category.
  Future<void> deleteCategory(
    String userId,
    String categoryId,
  ) async {
    await _categoriesCollection(userId)
        .doc(categoryId)
        .delete();
  }
}
