
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../providers/category_provider.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  // Tracks categories currently being deleted.
  final Set<String> _deletingCategoryIds = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final userId =
          context.read<AuthProvider>().currentUser?.uid;

      if (userId != null) {
        context.read<CategoryProvider>().loadCategories(userId);
      }
    });
  }

  Color _parseColor(String value) {
    try {
      final hex = value.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF7C4DFF);
    }
  }

  Future<void> _showCategoryDialog({
    CategoryEntity? category,
  }) async {
    final result = await showDialog<CategoryEntity>(
      context: context,
      builder: (_) {
        return _CategoryFormDialog(
          category: category,
        );
      },
    );

    if (result == null || !mounted) return;

    final userId =
        context.read<AuthProvider>().currentUser?.uid;

    if (userId == null) return;

    try {
      final provider = context.read<CategoryProvider>();

      if (category == null) {
        await provider.addCategory(userId, result);
      } else {
        await provider.updateCategory(userId, result);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            category == null
                ? 'Category added successfully!'
                : 'Category updated successfully!',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save category: $error'),
        ),
      );
    }
  }

  // Deletes a category after confirmation.
  Future<void> _deleteCategory(
    CategoryEntity category,
  ) async {
    // Prevent duplicate deletion requests.
    if (_deletingCategoryIds.isNotEmpty ||
        _deletingCategoryIds.contains(category.id)) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Category?'),
          content: Text(
            'Are you sure you want to delete "${category.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return;

    // Check again before starting the operation.
    if (_deletingCategoryIds.isNotEmpty ||
        _deletingCategoryIds.contains(category.id)) {
      return;
    }

    final userId =
        context.read<AuthProvider>().currentUser?.uid;

    if (userId == null) return;

    setState(() {
      _deletingCategoryIds.add(category.id);
    });

    try {
      await context.read<CategoryProvider>().deleteCategory(
            userId,
            category.id,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Category deleted successfully!'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete category: $error'),
        ),
      );
    } finally {
      // Always remove the loading state after completion.
      if (mounted) {
        setState(() {
          _deletingCategoryIds.remove(category.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
      ),
      body: _buildBody(provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _deletingCategoryIds.isNotEmpty
            ? null
            : () => _showCategoryDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Category'),
      ),
    );
  }

  Widget _buildBody(CategoryProvider provider) {
    if (provider.isLoading && provider.categories.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (provider.errorMessage != null &&
        provider.categories.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final userId = context
                      .read<AuthProvider>()
                      .currentUser
                      ?.uid;

                  if (userId != null) {
                    provider.loadCategories(userId);
                  }
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.categories.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.category_outlined,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              const Text(
                'No categories yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create categories to organize your tasks.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: provider.categories.length,
      separatorBuilder: (_, _) =>
          const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final category = provider.categories[index];
        final isDeleting =
            _deletingCategoryIds.contains(category.id);

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _parseColor(category.color),
              child: const Icon(
                Icons.category,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              category.name,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(category.color),
            trailing: isDeleting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                    ),
                  )
                : PopupMenuButton<String>(
                    enabled: _deletingCategoryIds.isEmpty,
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showCategoryDialog(
                          category: category,
                        );
                      } else if (value == 'delete') {
                        _deleteCategory(category);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

// Separate StatefulWidget owns the TextEditingController.
class _CategoryFormDialog extends StatefulWidget {
  final CategoryEntity? category;

  const _CategoryFormDialog({
    this.category,
  });

  @override
  State<_CategoryFormDialog> createState() =>
      _CategoryFormDialogState();
}

class _CategoryFormDialogState
    extends State<_CategoryFormDialog> {
  final TextEditingController _nameController =
      TextEditingController();

  final Uuid _uuid = const Uuid();

  static const List<Color> _colors = [
    Color(0xFF7C4DFF),
    Color(0xFF2196F3),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFFE91E63),
    Color(0xFF009688),
    Color(0xFF795548),
    Color(0xFF607D8B),
  ];

  late Color _selectedColor;

  @override
  void initState() {
    super.initState();

    _nameController.text = widget.category?.name ?? '';

    _selectedColor = _parseColor(
      widget.category?.color ?? '#7C4DFF',
    );
  }

  Color _parseColor(String value) {
    try {
      final hex = value.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return _colors.first;
    }
  }

  void _saveCategory() {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a category name.'),
        ),
      );
      return;
    }

    final category = CategoryEntity(
      id: widget.category?.id ?? _uuid.v4(),
      name: name,
      color:
          '#${_selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      createdAt:
          widget.category?.createdAt ?? DateTime.now(),
    );

    Navigator.of(context).pop(category);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.category == null
            ? 'Add Category'
            : 'Edit Category',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Category name',
                hintText: 'e.g. Study, Work, Personal',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _saveCategory(),
            ),
            const SizedBox(height: 20),
            const Text(
              'Choose a color',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _colors.map((color) {
                final isSelected = _selectedColor == color;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = color;
                    });
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface,
                              width: 3,
                            )
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 20,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveCategory,
          child: Text(
            widget.category == null ? 'Add' : 'Save',
          ),
        ),
      ],
    );
  }
}
