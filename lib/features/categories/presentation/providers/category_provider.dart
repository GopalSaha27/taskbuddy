
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../../../tasks/domain/repositories/task_repository.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repository;
  final TaskRepository _taskRepository;

  CategoryProvider(
    this._repository,
    this._taskRepository,
  );

  List<CategoryEntity> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  StreamSubscription<List<CategoryEntity>>? _categoriesSubscription;

  List<CategoryEntity> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Listen to real-time category updates.
  void loadCategories(String userId) {
    _categoriesSubscription?.cancel();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _categoriesSubscription = _repository.getCategories(userId).listen(
      (categories) {
        _categories = categories;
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

  // Add a new category.
  Future<void> addCategory(
    String userId,
    CategoryEntity category,
  ) async {
    try {
      _errorMessage = null;
      await _repository.addCategory(userId, category);
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Update an existing category.
  Future<void> updateCategory(
    String userId,
    CategoryEntity category,
  ) async {
    try {
      _errorMessage = null;
      await _repository.updateCategory(userId, category);
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Remove task references before deleting a category.
  Future<void> deleteCategory(
    String userId,
    String categoryId,
  ) async {
    try {
      _errorMessage = null;

      await _taskRepository.removeCategoryFromTasks(
        userId,
        categoryId,
      );

      await _repository.deleteCategory(
        userId,
        categoryId,
      );
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Clear current error.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Cancel stream when provider is disposed.
  @override
  void dispose() {
    _categoriesSubscription?.cancel();
    super.dispose();
  }
}
