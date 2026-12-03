import '../entities/category_entity.dart';

abstract class CategoryRepository {
  Future<void> addCategory(
    String userId,
    CategoryEntity category,
  );

  Stream<List<CategoryEntity>> getCategories(String userId);

  Future<CategoryEntity?> getCategoryById(
    String userId,
    String categoryId,
  );

  Future<void> updateCategory(
    String userId,
    CategoryEntity category,
  );

  Future<void> deleteCategory(
    String userId,
    String categoryId,
  );
}
