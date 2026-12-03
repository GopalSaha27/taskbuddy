import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource _remoteDataSource;

  CategoryRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> addCategory(
    String userId,
    CategoryEntity category,
  ) async {
    final categoryModel = CategoryModel(
      id: category.id,
      name: category.name,
      color: category.color,
      createdAt: category.createdAt,
    );

    await _remoteDataSource.addCategory(
      userId,
      categoryModel,
    );
  }

  @override
  Stream<List<CategoryEntity>> getCategories(String userId) {
    return _remoteDataSource.getCategories(userId).map(
      (categories) => categories
          .map((category) => category.toEntity())
          .toList(),
    );
  }

  @override
  Future<CategoryEntity?> getCategoryById(
    String userId,
    String categoryId,
  ) async {
    final category = await _remoteDataSource.getCategoryById(
      userId,
      categoryId,
    );

    return category?.toEntity();
  }

  @override
  Future<void> updateCategory(
    String userId,
    CategoryEntity category,
  ) async {
    final categoryModel = CategoryModel(
      id: category.id,
      name: category.name,
      color: category.color,
      createdAt: category.createdAt,
    );

    await _remoteDataSource.updateCategory(
      userId,
      categoryModel,
    );
  }

  @override
  Future<void> deleteCategory(
    String userId,
    String categoryId,
  ) async {
    await _remoteDataSource.deleteCategory(
      userId,
      categoryId,
    );
  }
}
